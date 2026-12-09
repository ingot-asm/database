// ============================================================================
//  The sqlite PDO driver (AArch64) — what pdo_sqlite adds on top of the SQL
//  engine's driver API: PDO's error messages, PHP's fetch types, PDO's
//  transaction calls. The operation table is Drivers/sqlite.s (DRIVER in
//  db.inc); contract: framework/View/ENGINE.md, "Database connection (D5)".
// ============================================================================
.include "ingot.inc"
.include "sqlite.inc"
.include "sql.inc"
.include "db.inc"

SECTION_CSTRING
l_dsq_sp:     .asciz " "
l_dsq_open1:  .asciz "SQLSTATE[HY000] ["
l_dsq_open2:  .asciz "] "
l_dsq_commit: .ascii "COMMIT"
l_dsq_rollback: .ascii "ROLLBACK"
    .byte 0

SECTION_TEXT

// (h, err) _dsq_open(path_cstr) — read-write (read-only when that fails)
FN _dsq_open
    b _sql_open

// (stmt, err) _dsq_prepare(h, sql, len) — blank text (whitespace,
// comments) prepares to no statement: 0, as sqlite3_prepare_v2
FN _dsq_prepare
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    bl _sql_prepare
    cbnz x1, 9f
    cbz x0, 9f
    ldr x9, [x0, #ST_KIND]
    cmp x9, #STK_EMPTY
    b.ne 9f
    mov x0, #0
9:  ldp x29, x30, [sp], #16
    ret

// err _dsq_bind(stmt, idx, t, a, b) — as sqlite3_bind_*: an index out of
// range is SQLITE_RANGE, "column index out of range" (the connection's error)
FN _dsq_bind
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    str x19, [sp, #16]
    mov x19, x0
    bl _sql_bind
    cbz x0, 9f
    ldr x9, [x19, #ST_DB]
    str x0, [x9, #DB_ERRCODE]
    mov x19, x9
    str x0, [sp, #24]
    bl _sq_errstr
    str x0, [x19, #DB_ERRMSG]
    ldr x0, [sp, #24]
9:  ldr x19, [sp, #16]
    ldp x29, x30, [sp], #32
    ret

// (t,a,b) _dsq_column(stmt, i) — PDO sqlite's PHP types: int, float,
// string (TEXT and BLOB), null
FN _dsq_column
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    bl _sql_column
    cmp x0, #V_BLOB
    b.ne 1f
    mov x0, #V_STR
1:  ldp x29, x30, [sp], #16
    ret

// cstr _dsq_error(h) — PDO's exception message for the connection's last
// error: "SQLSTATE[HY000]: General error: 1 no such table: x"
FN _dsq_error
    ENTER
    mov x19, x0
    bl _sql_errcode
    mov x20, x0
    bl _sql_sqlstate
    mov x21, x0                     // the prefix
    mov x0, #V_INT
    mov x1, x20
    mov x2, #0
    bl _val_to_str
    mov x22, x0
    mov x23, x1
    mov x0, x21
    bl _str_len
    mov x1, x0
    mov x0, x21
    mov x2, x22
    mov x3, x23
    bl _db_cat
    LA x2, l_dsq_sp
    mov x3, #1
    bl _db_cat
    mov x22, x0
    mov x23, x1
    mov x0, x19
    bl _sql_errmsg
    mov x24, x0
    bl _str_len
    mov x3, x0
    mov x2, x24
    mov x0, x22
    mov x1, x23
    bl _db_cat
    LEAVE

// cstr _dsq_openerr(err) — PDO's connect failure: "SQLSTATE[HY000] [14]
// unable to open database file"
FN _dsq_openerr
    ENTER
    mov x19, x0
    mov x0, #V_INT
    mov x1, x19
    mov x2, #0
    bl _val_to_str
    mov x2, x0
    mov x3, x1
    LA x0, l_dsq_open1
    mov x1, #17
    bl _db_cat
    LA x2, l_dsq_open2
    mov x3, #2
    bl _db_cat
    mov x20, x0
    mov x21, x1
    mov x0, x19
    bl _sq_errstr
    mov x22, x0
    bl _str_len
    mov x3, x0
    mov x2, x22
    mov x0, x20
    mov x1, x21
    bl _db_cat
    LEAVE

// bool _dsq_intxn(h) — not in autocommit mode (sqlite3_get_autocommit == 0)
FN _dsq_intxn
    ldr x0, [x0, #DB_INTXN]
    cmp x0, #0
    cset x0, ne
    ret

// err _dsq_commit(h) / _dsq_rollback(h) — PDO::commit() / rollBack()
FN _dsq_commit
    LA x1, l_dsq_commit
    mov x2, #6
    b _sql_exec
FN _dsq_rollback
    LA x1, l_dsq_rollback
    mov x2, #8
    b _sql_exec
