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
    .globl _drv_sqlite
_drv_sqlite:
    .quad l_drv_sqlite_name /* DRV_NAME */
    .quad _dsq_open /* DRV_OPEN */
    .quad _sql_close /* DRV_CLOSE */
    .quad _dsq_prepare /* DRV_PREPARE */
    .quad _dsq_bind /* DRV_BIND */
    .quad _sql_bind_index /* DRV_BINDNAME */
    .quad _sql_step /* DRV_STEP */
    .quad _sql_column_count /* DRV_NCOL */
    .quad _dsq_column /* DRV_COLUMN */
    .quad _sql_column_name /* DRV_COLNAME */
    .quad _sql_finalize /* DRV_FINALIZE */
    .quad _dsq_error /* DRV_ERROR */
    .quad _sql_changes /* DRV_CHANGES */
    .quad _sql_last_insert_rowid /* DRV_LASTID */
    .quad _sql_exec /* DRV_EXEC */
    .quad _dsq_intxn /* DRV_INTXN */
    .quad _dsq_commit /* DRV_COMMIT */
    .quad _dsq_rollback /* DRV_ROLLBACK */
    .quad _sql_errcode /* DRV_ERRCODE */
    .quad _dsq_openerr /* DRV_OPENERR */
.if (. - _drv_sqlite) != DRV_SIZE
.error "sqlite.s: the table does not match DRV_SIZE"
.endif

DRIVER "db.sqlite", _drv_sqlite  /* Connection finds it by name (registry.inc) */
