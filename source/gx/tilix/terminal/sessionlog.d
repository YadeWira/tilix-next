/*
 * This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
 * distributed with this file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */
module gx.tilix.terminal.sessionlog;

import std.datetime.systime : Clock;
import std.experimental.logger;
import std.file : exists, mkdirRecurse;
import std.format : format;
import std.path : buildPath;
import std.stdio : File;
import std.string : toStringz;

import glib.Util;

/**
 * Appends the rows of a terminal to a file once the cursor has left them, so
 * the log holds what was displayed rather than the raw byte stream.
 */
class SessionLog {
private:
    File file;
    long nextRow;

public:
    /**
     * Params:
     *  directory = Where to create the log, empty for the default
     *  id        = Terminal identifier, keeps simultaneous logs apart
     *  startRow  = First row to record
     */
    this(string directory, string id, long startRow) {
        import core.sys.posix.fcntl : open, O_CREAT, O_EXCL, O_WRONLY;
        import core.sys.posix.unistd : close;

        if (directory.length == 0) {
            directory = buildPath(Util.getUserDataDir(), "tilix-ng", "logs");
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
    }

    /**
     * Record the rows from the last call up to, but excluding, endRow.
     *
     * Params:
     *  endRow = The row the cursor is on
     *  read   = Returns the text of the rows from first to last inclusive
     */
    void update(long endRow, scope string delegate(long first, long last) read) {
        // The scrollback was cleared or the terminal reset
        if (endRow < nextRow) nextRow = endRow;
        if (endRow == nextRow) return;
        string text = read(nextRow, endRow - 1);
        nextRow = endRow;
        if (text.length == 0) return;
        file.write(text);
        if (text[$ - 1] != '\n') file.write('\n');
        file.flush();
    }

    void close() {
        file.close();
    }
}
