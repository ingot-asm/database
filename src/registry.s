// ============================================================================
//  The database layer's registrations (include/registry.inc). The sqlite
//  driver registers itself in Drivers/sqlite.s.
// ============================================================================
.include "ingot.inc"

HOOK HOOK_REQUEST_END, 10, _database_request_end  /* PDO's destructor: roll back what the request left open */
HOOK HOOK_THREAD_EXIT, 10, _database_on_thread_exit  /* before the SQL engine frees its block (order 20) */

// --- the DB facade and the connection object (Connection.<arch>.s)
SECTION_CSTRING
l_cls_sqlconn: .asciz "Illuminate\\Database\\SQLiteConnection"

STATICS "DB::", _database_facade             /* DB::select(…) → _database_facade("select", …) */
OBJ_CLASS OBJ_DBCONN, l_cls_sqlconn, method=_database_method  /* DB::connection(): resolves its own methods */
