/*
 * This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
 * distributed with this file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */
module gx.tilix.bookmark.bmtreeview;

import std.conv;
import std.experimental.logger;
import std.string;
import std.traits;
import std.typecons : No;

import gdk.content_provider : ContentProvider;
import gdkpixbuf.pixbuf : Pixbuf;
import gdk.types : DragAction, ModifierType;

import gobject.types : GType, GTypeEnum;
import gobject.value : Value;

import gtk.cell_renderer_pixbuf : CellRendererPixbuf;
import gtk.cell_renderer_text : CellRendererText;
import gtk.drag_source : DragSource;
import gtk.drop_target : DropTarget;
import gtk.tree_view_column : TreeViewColumn;
import gtk.tree_iter : TreeIter;
import gtk.tree_model : TreeModel;
import gtk.tree_model_filter : TreeModelFilter;
import gtk.tree_path : TreePath;
import gtk.tree_store : TreeStore;
import gtk.tree_view : TreeView;
import gtk.types : TreeViewDropPosition;
import gtk.widget : Widget;

import gx.i18n.l10n;

import gx.tilix.bookmark.manager;

enum Columns : uint {
    ICON = 0,
    NAME = 1,
    UUID = 2,
    FILTER = 3
}

TreeStore createBMTreeModel(Pixbuf[] icons, bool foldersOnly) {
    TreeStore ts = TreeStore.new_([Pixbuf._getGType(), GTypeEnum.String, GTypeEnum.String, GTypeEnum.Boolean]);
    loadBookmarks(ts, null, bmMgr.root, foldersOnly, icons);
    return ts;
}

class BMTreeView: TreeView {
private:
    TreeStore ts;
    TreeModelFilter filter;
    string _filterText;
    Pixbuf[] icons;

    bool ignoreOperationFlag = false;
    string deletedBookmarkUUID;

    enum BOOKMARK_DND = "bookmark";

    enum DropTargets {
        BOOKMARK
    };


    void createColumns() {
        CellRendererPixbuf crp = new CellRendererPixbuf();
        crp.setProperty("stock-size", 16);
        appendColumn(makeColumn(_("Icon"), crp, "pixbuf", Columns.ICON));

        TreeViewColumn column = makeColumn(_("Name"), new CellRendererText(), "text", Columns.NAME);
        column.setExpand(true);
        appendColumn(column);

        column = makeColumn("UUID", new CellRendererText(), "text", Columns.UUID);
        column.setVisible(false);
        appendColumn(column);

        column = makeColumn("Filter", new CellRendererText(), "text", Columns.FILTER);
        column.setVisible(false);
        appendColumn(column);
    }

    /**
     * GID exposes only GtkTreeViewColumn's plain constructor, so the
     * title/renderer/attribute triple that gtk-d took as constructor arguments is
     * assembled here instead.
     */
    static TreeViewColumn makeColumn(T)(string title, T renderer, string attribute, Columns column) {
        TreeViewColumn result = new TreeViewColumn();
        result.setTitle(title);
        result.packStart(renderer, true);
        result.addAttribute(renderer, attribute, column);
        return result;
    }

    /** gtk-d convenience with no GID equivalent: resolve the selected row. */
    private TreeIter selectedIter() {
        TreeModel model;
        TreeIter iter;
        if (!getSelection().getSelected(model, iter)) return null;
        return iter;
    }

    /** gtk-d convenience with no GID equivalent: read a column as a GValue. */
    private static Value getValueOf(TreeModel model, TreeIter iter, Columns column) {
        Value v;
        model.getValue(iter, column, v);
        return v;
    }

    /** gtk-d convenience with no GID equivalent: read a string column. */
    private static string valueString(TreeModel model, TreeIter iter, Columns column) {
        Value v;
        model.getValue(iter, column, v);
        return v is null ? null : v.getString();
    }

    FolderBookmark getParentBookmark(Bookmark bm, out TreeIter parent) {
        parent = selectedIter();
        if (parent is null) return null;
        if (!getModel().iterHasChild(parent)) {
            if (!getModel().iterParent(parent, parent)) {
                parent = null;
                return bmMgr.root;
            }
        }
        return cast(FolderBookmark) bmMgr.get(valueString(getModel(), parent, Columns.UUID));
    }

    /**
     * Updates the filter and returns the TreePath
     * of the node that should be focused.
     */
    void updateFilter() {

        void checkFilter(TreeIter iter) {
            string name = valueString(ts, iter, Columns.NAME);
            bool visible = filterText.length == 0 || name.indexOf(filterText, No.caseSensitive) >= 0;
            ts.setValue(iter, Columns.FILTER, new Value(visible));
            if (visible) {
                TreeIter parent = iter;
                Value value = new Value();
                // Walk up the parent hierarchy and set it's visibility to true
                while (ts.iterParent(parent, parent)) {
                    // has parent visibility already been set?
                    ts.getValue(parent, Columns.FILTER, value);
                    if (value.getBoolean()) break;
                    ts.setValue(parent, Columns.FILTER, new Value(true));
                    //if (!ts.iterParent(parent, parent)) break;
                }
            }
            if (ts.iterHasChild(iter)) {
                TreeIter child;
                ts.iterChildren(child, iter);
                while (child !is null) {
                    checkFilter(child);
                    if (!ts.iterNext(child)) break;
                }
            }
        }

         TreeIter iter;
         if (ts.getIterFirst(iter)) {
            while (iter !is null) {
                checkFilter(iter);
                if (!ts.iterNext(iter)) break;
            }
         }
    }

    void selectFirstFilteredLeaf() {
        bool focusLeaf(TreeIter iter) {
            string uuid = valueString(filter, iter, Columns.UUID);
            FolderBookmark bm = cast(FolderBookmark) bmMgr.get(uuid);
            if (bm is null) {
                getSelection().selectIter(iter);
                return true;
            }
            if (filter.iterHasChild(iter)) {
                TreeIter child;
                filter.iterChildren(child, iter);
                while (child !is null) {
                    if (focusLeaf(child)) return true;
                    if (!filter.iterNext(child)) break;
                }
            }
            return false;
        }

        TreeIter iter;
        if (filter.getIterFirst(iter)) {
            while (iter !is null) {
                if (focusLeaf(iter)) return;
                if (!filter.iterNext(iter)) break;
            }
        }
    }

// Drag and drop functionality
private:

    // GTK4 replaced the drag-data-get signal with GtkDragSource::prepare, which
    // returns a GdkContentProvider instead of filling a GtkSelectionData. The
    // payload is the same as before: the source row's tree path as a string.
    ContentProvider onDragPrepare(double x, double y) {
        TreeIter iter = selectedIter();
        if (iter is null) return null;
        return ContentProvider.newForValue(new Value(ts.getPath(iter).toString()));
    }

    // GTK4 replaced drag-data-received with GtkDropTarget::drop, which delivers
    // the payload as a GValue and the position as doubles. Everything below is
    // unchanged: the drop still has to move the bookmark in bmMgr as well as the
    // row in the store, otherwise the reorder would not be persisted.
    bool onDrop(Value value, double x, double y) {
        TreePath pathTarget;
        TreeViewDropPosition tvdp;
        if (!getDestRowAtPos(cast(int) x, cast(int) y, pathTarget, tvdp)) return false;
        TreeIter target;
        ts.getIter(target, pathTarget);

        string dataPath = value.getString();
        tracef("Data received %s", dataPath);
        if (dataPath.length == 0) return false;
        TreePath pathSource = TreePath.newFromString(dataPath);
        TreeIter source;
        ts.getIter(source, pathSource);

        //Move bookmark first
        Bookmark bmTarget = bmMgr.get(valueString(ts, target, Columns.UUID));
        Bookmark bmSource = bmMgr.get(valueString(ts, source, Columns.UUID));
        try {
            switch (tvdp) {
                case TreeViewDropPosition.Before:
                    bmMgr.moveBefore(bmTarget, bmSource);
                    break;
                case TreeViewDropPosition.After:
                    bmMgr.moveAfter(bmTarget, bmSource);
                    break;
                case TreeViewDropPosition.IntoOrBefore:
                ..
                case TreeViewDropPosition.IntoOrAfter:
                    FolderBookmark fb = cast(FolderBookmark) bmTarget;
                    if (fb is null) {
                        error("Unexpected, not a folder bookmark, bookmark not moved");
                        return false;
                    }
                    bmMgr.moveInto(fb, bmSource);
                    break;
                default:
                    error("Unexpected value for TreeViewDropPosition, should never get here");
                    return false;

            }
        } catch (Exception e) {
            error("Could not perform operation, error occurred");
            error(e);
            return false;
        }

        TreeIter iter;
        final switch (tvdp) {
            case TreeViewDropPosition.Before:
                TreeIter iterParent;
                if (!ts.iterParent(iterParent, target)) {
                    iterParent = null;
                }
                ts.insertBefore(iter, iterParent, target);
                break;
            case TreeViewDropPosition.After:
                TreeIter iterParent;
                if (!ts.iterParent(iterParent, target)) {
                    iterParent = null;
                }
                ts.insertAfter(iter, iterParent, target);
                break;
            case TreeViewDropPosition.IntoOrBefore:
                ts.append(iter, target);
                break;
            case TreeViewDropPosition.IntoOrAfter:
                ts.append(iter, target);
                break;
        }

        foreach(column; EnumMembers!Columns) {
            Value copied;
            ts.getValue(source, column, copied);
            ts.setValue(iter, column, copied);
        }
        ts.remove(source);
        return true;
    }

    void setupDragAndDrop() {
        // GtkTargetEntry and the drag-data-get/received signals are gone in GTK4;
        // drag and drop is driven by controllers attached to the widget. The
        // built-in model reorder (enableModelDragSource/Dest) is deliberately not
        // used, because it would move the row without telling bmMgr and the change
        // would never be persisted.
        DragSource source = new DragSource();
        source.setActions(DragAction.Move);
        source.connectPrepare(&onDragPrepare);
        addController(source);

        DropTarget dest = new DropTarget(GTypeEnum.String, DragAction.Move);
        dest.connectDrop(&onDrop);
        addController(dest);
    }

public:
    this(bool enableFilter = false, bool foldersOnly = false, bool reorganizeable = false) {
        super();
        icons = getBookmarkIcons(this);
        ts = createBMTreeModel(icons, foldersOnly);

        if (enableFilter) {
            filter = cast(TreeModelFilter) ts.filterNew(null);
            filter.setVisibleColumn(Columns.FILTER);
            setModel(filter);
        } else {
            setModel(ts);
            if (reorganizeable) {
                setupDragAndDrop();
            }
        }
        createColumns();
    }

    Bookmark getSelectedBookmark() {
        TreeIter selected = selectedIter();
        if (selected is null) return null;
        return bmMgr.get(valueString(getModel(), selected, Columns.UUID));
    }

    /**
     * Adds a bookmark to the treeview based on the selected
     * bookmark. Returns the FolderBookmark to which the
     * bookmark was added.
     */
    FolderBookmark addBookmark(Bookmark bm) {
        TreeIter parent;
        FolderBookmark fbm = cast(FolderBookmark) getSelectedBookmark();
        if (fbm is null) {
            fbm = getParentBookmark(bm, parent);
            if (fbm is null) {
                fbm = bmMgr.root;
            }
        } else {
            parent = selectedIter();
        }

        bmMgr.add(fbm, bm);
        ignoreOperationFlag = true;
        TreeIter iter = addBookmarktoParent(ts, parent, bm, icons);
        ignoreOperationFlag = false;
        if (parent !is null) {
            expandRow(ts.getPath(parent), false);
        }
        getSelection().selectIter(iter);
        return fbm;
    }

    /**
     * Removes selected bookmark.
     */
    void removeBookmark() {
        TreeIter selected = selectedIter();
        Bookmark bm = getSelectedBookmark();
        if (selected is null || bm is null) return;

        bmMgr.remove(bm);
        ignoreOperationFlag = true;
        ts.remove(selected);
        ignoreOperationFlag = false;
    }

    /**
     * Update the selected bookmark.
     */
    void updateBookmark(Bookmark bm) {
        TreeIter selected = selectedIter();
        if (selected is null || valueString(ts, selected, Columns.UUID) != bm.uuid) return;
        ts.setValue(selected, Columns.NAME, new Value(bm.name));
    }

    @property string filterText() {
        return _filterText;
    }

    @property void filterText(string value) {
        if (filter is null) {
            error("Cannot filter treeview, filter not created");
            return;
        }

        if (_filterText != value) {
            _filterText = value;
            updateFilter();
            trace("Refilter");
            filter.refilter();
            expandAll();
            selectFirstFilteredLeaf();
        }
    }
}

private:

void loadBookmarks(TreeStore ts, TreeIter current, FolderBookmark parent, bool foldersOnly, Pixbuf[] icons) {
    foreach(bm; parent) {
        FolderBookmark fm = cast(FolderBookmark)bm;
        if (foldersOnly && fm is null) {
            continue;
        }
        TreeIter childIter = addBookmarktoParent(ts, current, bm, icons);
        if (fm !is null) {
            loadBookmarks(ts, childIter, fm, foldersOnly, icons);
        }
    }
}

/**
 * GID's TreeStore.append fills an out parameter rather than returning the new
 * iterator the way gtk-d's createIter did.
 */
TreeIter appendIter(TreeStore ts, TreeIter parent) {
    TreeIter result;
    ts.append(result, parent);
    return result;
}

TreeIter addBookmarktoParent(TreeStore ts, TreeIter parent, Bookmark bm, Pixbuf[] icons) {
    TreeIter result = appendIter(ts, parent);
    ts.setValue(result, Columns.ICON, new Value(icons[cast(uint)bm.type()]));
    ts.setValue(result, Columns.NAME, new Value(bm.name));
    ts.setValue(result, Columns.UUID, new Value(bm.uuid));
    ts.setValue(result, Columns.FILTER, new Value(true));
    return result;
}