# ============================================================================
#  The sqlite PDO driver (x86-64) — what pdo_sqlite adds on top of the SQL
#  engine's driver API: PDO's error messages, PHP's fetch types, PDO's
#  transaction calls. The operation table is Drivers/sqlite.s (DRIVER in
#  db.inc); contract: framework/View/ENGINE.md, "Database connection (D5)".
#  x86-64 port of Sqlite.arm64.s.
# ============================================================================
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

# (h, err) _dsq_open(path_cstr) — read-write (read-only when that fails)
FN _dsq_open
    jmp _sql_open

# (stmt, err) _dsq_prepare(h, sql, len) — blank text (whitespace,
# comments) prepares to no statement: 0, as sqlite3_prepare_v2
FN _dsq_prepare
    sub rsp, 8
    call _sql_prepare
    test rdx, rdx
    jnz 9f
    test rax, rax
    jz 9f
    cmp qword ptr [rax + ST_KIND], STK_EMPTY
    jne 9f
    xor eax, eax
9:  add rsp, 8
    ret

# err _dsq_bind(stmt, idx, t, a, b) — as sqlite3_bind_*: an index out of
# range is SQLITE_RANGE, "column index out of range" (the connection's error)
FN _dsq_bind
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    call _sql_bind
    test rax, rax
    jz 9f
    mov rbx, qword ptr [rbx + ST_DB]
    mov qword ptr [rbx + DB_ERRCODE], rax
    mov r12, rax
    mov rdi, rax
    call _sq_errstr
    mov qword ptr [rbx + DB_ERRMSG], rax
    mov rax, r12
9:  add rsp, 8
    pop r12
    pop rbx
    ret

# (t,a,b) _dsq_column(stmt, i) — PDO sqlite's PHP types: int, float,
# string (TEXT and BLOB), null
FN _dsq_column
    sub rsp, 8
    call _sql_column
    cmp rax, V_BLOB
    jne 1f
    mov eax, V_STR
1:  add rsp, 8
    ret

# cstr _dsq_error(h) — PDO's exception message for the connection's last
# error: "SQLSTATE[HY000]: General error: 1 no such table: x"
#   rbx h, r12 code, r13 prefix, r14/r15 the text so far
FN _dsq_error
    ENTER
    mov rbx, rdi
    call _sql_errcode
    mov r12, rax
    mov rdi, rax
    call _sql_sqlstate
    mov r13, rax                    # the prefix
    mov edi, V_INT
    mov rsi, r12
    xor edx, edx
    call _val_to_str
    mov r14, rax
    mov r15, rdx
    mov rdi, r13
    call _str_len
    mov rsi, rax
    mov rdi, r13
    mov rdx, r14
    mov rcx, r15
    call _db_cat
    mov rdi, rax
    mov rsi, rdx
    LA rdx, l_dsq_sp
    mov ecx, 1
    call _db_cat
    mov r14, rax
    mov r15, rdx
    mov rdi, rbx
    call _sql_errmsg
    mov r13, rax
    mov rdi, rax
    call _str_len
    mov rcx, rax
    mov rdx, r13
    mov rdi, r14
    mov rsi, r15
    call _db_cat
    LEAVE

# cstr _dsq_openerr(err) — PDO's connect failure: "SQLSTATE[HY000] [14]
# unable to open database file"
FN _dsq_openerr
    ENTER
    mov rbx, rdi
    mov edi, V_INT
    mov rsi, rbx
    xor edx, edx
    call _val_to_str
    mov rcx, rdx
    mov rdx, rax
    LA rdi, l_dsq_open1
    mov esi, 17
    call _db_cat
    mov rdi, rax
    mov rsi, rdx
    LA rdx, l_dsq_open2
    mov ecx, 2
    call _db_cat
    mov r12, rax
    mov r13, rdx
    mov rdi, rbx
    call _sq_errstr
    mov r14, rax
    mov rdi, rax
    call _str_len
    mov rcx, rax
    mov rdx, r14
    mov rdi, r12
    mov rsi, r13
    call _db_cat
    LEAVE

# bool _dsq_intxn(h) — not in autocommit mode (sqlite3_get_autocommit == 0)
FN _dsq_intxn
    xor eax, eax
    cmp qword ptr [rdi + DB_INTXN], 0
    setne al
    ret

# err _dsq_commit(h) / _dsq_rollback(h) — PDO::commit() / rollBack()
FN _dsq_commit
    LA rsi, l_dsq_commit
    mov edx, 6
    jmp _sql_exec
FN _dsq_rollback
    LA rsi, l_dsq_rollback
    mov edx, 8
    jmp _sql_exec
