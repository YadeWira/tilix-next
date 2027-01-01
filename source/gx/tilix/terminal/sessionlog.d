/*
 * This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
 * distributed with this file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */
module gx.tilix.terminal.sessionlog;

import std.datetime.systime : Clock;
import std.experimental.logger;
import std.file : exists, mkdirRecurse;
import std.format : format;
import std.path : buildPath, expandTilde, isAbsolute;
import std.stdio : File;
import std.string : strip, toStringz;

import glib.Util;

/**
 * Appends the rows of a terminal to a file once the cursor has left them, so
 * the log holds what was displayed rather than the raw byte stream.
 */
class SessionLog {
private:
    File file;
    long nextRow;
    long columns;
    // Last non blank row written, used to notice that the rows on screen are
    // no longer the ones that were being logged
    long anchorRow = -1;
    string anchorText;

public:
    /// What the terminal looks like at the time of an update
    struct Screen {
        long endRow;      /// The row the cursor is on
        long columns;
        long ringRows;    /// Rows held, scrollback included
        long visibleRows;
        bool scrollback;  /// Whether the profile keeps any scrollback
    }

    /**
     * Params:
     *  directory = Where to create the log, empty for the default
     *  id        = Terminal identifier, keeps simultaneous logs apart
     *  startRow  = First row to record
     *  columns   = Current width of the terminal
     */
    this(string directory, string id, long startRow, long columns) {
        import core.sys.posix.fcntl : open, O_CREAT, O_EXCL, O_WRONLY;
        import core.sys.posix.unistd : close;

        if (directory.length == 0) {
            directory = buildPath(Util.getUserDataDir(), "tilix-next", "logs");
        } else {
            directory = expandTilde(directory);
            if (!isAbsolute(directory)) directory = buildPath(Util.getHomeDir(), directory);
        }
        mkdirRecurse(directory);
        auto now = Clock.currTime();
        string path = buildPath(directory, format("%04d%02d%02d-%02d%02d%02d-%s.log",
                now.year, cast(int) now.month, now.day, now.hour, now.minute, now.second,
                id.length > 8 ? id[0 .. 8] : id));
        // Output can contain secrets, create the file private to the user
        int fd = open(path.toStringz, O_CREAT | O_EXCL | O_WRONLY, 384 /* 0600 */);
        if (fd >= 0) close(fd);
        file = File(path, "a");
        nextRow = startRow;
        this.columns = columns;
    }

    /**
     * Record the rows from the last call up to, but excluding, screen.endRow.
     * Rows are numbered from the start of the session and only grow, so the
     * log never goes back. The alternate screen has its own, unrelated
     * numbering and is recognised by the anchor row not matching while there
     * is no history.
     *
     * Params:
     *  screen = The state of the terminal
     *  last   = Set for the final write, when no more output follows
     *  read   = Returns the text of the rows from first to last inclusive
     */
    void update(Screen screen, bool last, scope string delegate(long first, long last) read) {
        // A new width rewraps the history and renumbers it
        if (screen.columns != columns) {
            columns = screen.columns;
            nextRow = screen.endRow;
            anchorRow = -1;
            return;
        }
        if (!last && screen.scrollback && anchorRow >= 0 && read(anchorRow, anchorRow) != anchorText) {
            // Alternate screen, or history just cleared: wait
            if (screen.ringRows <= screen.visibleRows) return;
            anchorRow = -1;
        }
        if (screen.endRow <= nextRow) return;
        // Output can leave the scrollback before it was read
        if (screen.endRow - screen.ringRows > nextRow) {
            nextRow = screen.endRow - screen.ringRows;
            file.writeln("[... output lost, it left the scrollback before it was logged ...]");
        }
        string text = read(nextRow, screen.endRow - 1);
        foreach_reverse (row; nextRow .. screen.endRow) {
            string line = read(row, row);
            if (line.strip.length > 0) {
                anchorRow = row;
                anchorText = line;
                break;
            }
            // Blank tails are short, do not scan a whole burst
            if (screen.endRow - row > 50) break;
        }
        nextRow = screen.endRow;
        if (text.length == 0) return;
        file.write(text);
        if (text[$ - 1] != '\n') file.write('\n');
        file.flush();
    }

    void close() {
        file.close();
    }
}

unittest {
    import std.file : readText, remove, rmdir, tempDir, dirEntries, SpanMode;
    import std.array : array, join;
    import std.uuid : randomUUID;

    string directory = buildPath(tempDir(), "tilix-log-" ~ randomUUID().toString());
    string[long] rows;
    string read(long first, long last) {
        string[] result;
        foreach (row; first .. last + 1) result ~= rows.get(row, "");
        return result.join("\n");
    }

    SessionLog log = new SessionLog(directory, "test", 0, 80);
    rows = [0: "a", 1: "b"];
    log.update(SessionLog.Screen(2, 80, 10, 10, true), false, &read);
    // Cursor up and down again must not repeat rows
    log.update(SessionLog.Screen(1, 80, 10, 10, true), false, &read);
    log.update(SessionLog.Screen(2, 80, 10, 10, true), false, &read);
    // Alternate screen: other rows, no history
    rows = [0: "vim", 1: "vim", 2: "vim"];
    log.update(SessionLog.Screen(3, 80, 10, 10, true), false, &read);
    // Back on the normal screen
    rows = [0: "a", 1: "b", 2: "c"];
    log.update(SessionLog.Screen(3, 80, 10, 10, true), false, &read);
    // A new width renumbers the rows
    log.update(SessionLog.Screen(5, 40, 10, 10, true), false, &read);
    rows[5] = "d";
    log.update(SessionLog.Screen(6, 40, 10, 10, true), false, &read);
    log.close();

    auto files = dirEntries(directory, SpanMode.shallow).array;
    assert(files.length == 1);
    assert(readText(files[0].name) == "a\nb\nc\nd\n", readText(files[0].name));
    remove(files[0].name);
    rmdir(directory);
}
