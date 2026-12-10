// ============================================================================
//  database/tvars.inc — per-thread state of Database: the thread's
//  connection (Connection.<arch>.s; closed by _database_on_thread_exit).
//  TVAR name, size[, align] — see core/thread.inc.
// ============================================================================
TVAR _db_conn, 8
