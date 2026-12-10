// ============================================================================
//  db.inc — the database connection layer (phase D5): driver vtable and the
//  per-thread connection. Contract: framework/View/ENGINE.md, "Database
//  connection (D5)".
// ============================================================================

// --- DRIVER: a PDO driver's operations (one const table per driver, e.g.
//  _database_drv_sqlite in framework/Database/Drivers/sqlite.s). Every function takes
//  the driver's handle (connection) or statement as its first argument.
.equ DRV_NAME,     0    /* cstr: config 'driver' ("sqlite") */
.equ DRV_OPEN,     8    /* (h, err) open(path_cstr) */
.equ DRV_CLOSE,    16   /* void close(h) */
.equ DRV_PREPARE,  24   /* (stmt, err) prepare(h, sql, len); stmt 0 = no statement (blank text) */
.equ DRV_BIND,     32   /* err bind(stmt, idx, t,a,b) — 1-based; sets h's error */
.equ DRV_BINDNAME, 40   /* idx | 0  bind_index(stmt, name_ptr, name_len) — name with its prefix */
.equ DRV_STEP,     48   /* DRV_ROW | DRV_DONE | err  step(stmt) */
.equ DRV_NCOL,     56   /* n ncol(stmt) */
.equ DRV_COLUMN,   64   /* (t,a,b) column(stmt, i) — PHP types (a BLOB is a string) */
.equ DRV_COLNAME,  72   /* (ptr, len) colname(stmt, i) */
.equ DRV_FINALIZE, 80   /* void finalize(stmt) */
.equ DRV_ERROR,    88   /* cstr error(h) — PDO's message for h's last error ("SQLSTATE[…]: …") */
.equ DRV_CHANGES,  96   /* n changes(h) — PDOStatement::rowCount() */
.equ DRV_LASTID,   104  /* id last_insert_id(h) */
.equ DRV_EXEC,     112  /* err exec(h, sql, len) — PDO::exec: every statement */
.equ DRV_INTXN,    120  /* bool in_transaction(h) — PDO::inTransaction() */
.equ DRV_COMMIT,   128  /* err commit(h) — PDO::commit() (in a transaction) */
.equ DRV_ROLLBACK, 136  /* err rollback(h) — PDO::rollBack() (in a transaction) */
.equ DRV_ERRCODE,  144  /* code errcode(h) */
.equ DRV_OPENERR,  152  /* cstr open_error(err) — PDO's connect message ("SQLSTATE[HY000] [14] …") */
.equ DRV_SIZE,     160

.equ DRV_ROW,  100
.equ DRV_DONE, 101
.equ DB_E_CANTOPEN, 14  /* DRV_OPENERR's code for a database that cannot be opened (SQLITE_CANTOPEN) */

// --- CONN: one Illuminate\Database\Connection (persistent heap, one per
//  thread and connection name; the thread's T_db_conn points at it). The handle stays open across requests; the per-request state
//  (transaction level, query log) is reset by _database_request_end.
.equ CN_DRV,     0      /* DRIVER* */
.equ CN_H,       8      /* driver handle, 0 until the first query (PDO is lazy) */
.equ CN_NAME,    16     /* cstr: the connection name ("sqlite") */
.equ CN_DB,      24     /* heap cstr: config 'database' as configured */
.equ CN_FK,      32     /* foreign_key_constraints: -1 unset, 0, 1 */
.equ CN_TXN,     40     /* transaction level (Connection::$transactions) */
.equ CN_LOG,     48     /* loggingQueries */
.equ CN_QLOG,    56     /* ARR* (arena) of the query log, or 0 */
.equ CN_FRESH,   64     /* 1 once this request's connector PRAGMAs ran */
.equ CN_SIZE,    80
