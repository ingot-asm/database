// ============================================================================
//  The sqlite PDO driver's operation table (DRIVER, db.inc) — shared by
//  every target; the functions are the SQL engine's driver API
//  (Database/Sqlite/Api.<arch>.s) and the wrappers in Sqlite.<arch>.s.
// ============================================================================
.include "ingot.inc"
.include "db.inc"

SECTION_CSTRING
l_drv_sqlite_name: .asciz "sqlite"

SECTION_CONST
    .p2align 3
    .globl _database_drv_sqlite
_database_drv_sqlite:
    .quad l_drv_sqlite_name /* DRV_NAME */
    .quad _database_dsq_open /* DRV_OPEN */
    .quad _sqlite_close /* DRV_CLOSE */
    .quad _database_dsq_prepare /* DRV_PREPARE */
    .quad _database_dsq_bind /* DRV_BIND */
    .quad _sqlite_bind_index /* DRV_BINDNAME */
    .quad _sqlite_step /* DRV_STEP */
    .quad _sqlite_column_count /* DRV_NCOL */
    .quad _database_dsq_column /* DRV_COLUMN */
    .quad _sqlite_column_name /* DRV_COLNAME */
    .quad _sqlite_finalize /* DRV_FINALIZE */
    .quad _database_dsq_error /* DRV_ERROR */
    .quad _sqlite_changes /* DRV_CHANGES */
    .quad _sqlite_last_insert_rowid /* DRV_LASTID */
    .quad _sqlite_exec /* DRV_EXEC */
    .quad _database_dsq_intxn /* DRV_INTXN */
    .quad _database_dsq_commit /* DRV_COMMIT */
    .quad _database_dsq_rollback /* DRV_ROLLBACK */
    .quad _sqlite_errcode /* DRV_ERRCODE */
    .quad _database_dsq_openerr /* DRV_OPENERR */
.if (. - _database_drv_sqlite) != DRV_SIZE
.error "sqlite.s: the table does not match DRV_SIZE"
.endif

DRIVER "db.sqlite", _database_drv_sqlite  /* Connection finds it by name (registry.inc) */
