# ============================================================================
#  Illuminate\Database\Connection (x86-64) — the DB facade and connection
#  objects over a PDO-like driver (DRIVER, db.inc; the sqlite driver is
#  Database/Drivers). Contract: framework/View/ENGINE.md, "Database
#  connection (D5)"; Laravel's source of truth: Connection.php,
#  Concerns/ManagesTransactions.php, QueryException.php,
#  Connectors/SQLiteConnector.php. x86-64 port of Connection.arm64.s.
#
#    (t,a,b) _database_facade(name_ptr, name_len, argv, argc)   DB::<name>(...)
#    (t,a,b) _database_method(recv_slot, name_ptr, name_len, argv, argc)
#                                      a method of a connection object
#    CONN*   _database_conn(name_ptr, name_len)   the thread's connection (len 0 =
#                                      the default); 0 + an exception when
#                                      the name is not configured
#    void    _database_request_end()         roll back what the request left open,
#                                      reset the per-request state
#    void    _database_thread_exit(conn)     close and free (the thread is ending)
#    void    _database_on_thread_exit(ctx)   HOOK_THREAD_EXIT: _database_thread_exit of ctx's connection
#    (p, l)  _database_cat(p1, l1, p2, l2)   arena concatenation, NUL-terminated
#
#  One connection per thread (T_db_conn, database/tvars.inc), opened at
#  its first query and kept across requests, like a persistent PDO; its
#  connector PRAGMAs run again at the first query of every request (Laravel
#  connects per request). Errors are PHP exceptions (_core_val_throw): the class
#  and message Laravel throws.
#
#  Register mapping: arm64 x19..x23 → rbx, r12..r15; x24..x28 live in
#  frame locals (named per function).
# ============================================================================
.include "ingot.inc"
.include "db.inc"

.equ K_SELECT, 0
.equ K_STATEMENT, 1
.equ K_AFFECTING, 2
.equ K_UNPREPARED, 3

SECTION_CSTRING
l_exc_query:    .asciz "Illuminate\\Database\\QueryException"
l_exc_unique:   .asciz "Illuminate\\Database\\UniqueConstraintViolationException"
l_exc_multi:    .asciz "Illuminate\\Database\\MultipleColumnsSelectedException"
l_exc_deadlock: .asciz "Illuminate\\Database\\DeadlockException"
l_exc_noexist:  .asciz "Illuminate\\Database\\SQLiteDatabaseDoesNotExistException"
l_exc_pdo:      .asciz "PDOException"
l_exc_value:    .asciz "ValueError"
l_exc_arg:      .asciz "InvalidArgumentException"
l_exc_badm:     .asciz "BadMethodCallException"
l_empty:        .asciz ""
l_sqlite:       .asciz "sqlite"
l_write:        .asciz "write"
l_qmark:        .asciz "?"
l_colon:        .asciz ":"
l_k_query:      .asciz "query"
l_k_bindings:   .asciz "bindings"
l_k_time:       .asciz "time"
l_k_rwt:        .asciz "readWriteType"
l_m_conn1:      .asciz " (Connection: "
l_m_db:         .asciz ", Database: "
l_m_sql:        .asciz ", SQL: "
l_m_close:      .asciz ")"
l_nc1:          .asciz "Database connection ["
l_nc2:          .asciz "] not configured."
l_ne1:          .asciz "Database file at path ["
l_ne2:          .asciz "] does not exist. Ensure this is an absolute path to the database."
l_bm1:          .asciz "Method Illuminate\\Database\\SQLiteConnection::"
l_bm2:          .asciz " does not exist."
l_noactive:     .asciz "There is no active transaction"
l_e_prepare:    .asciz "PDO::prepare(): Argument #1 ($query) must not be empty"
l_e_exec:       .asciz "PDO::exec(): Argument #1 ($statement) must not be empty"
l_e_oom:        .asciz "Out of memory"
l_unique:       .asciz "unique constraint failed: "
l_dbfile:       .asciz "/database/database.sqlite"
l_fk1:          .ascii "pragma foreign_keys = 1"
l_fk0:          .ascii "pragma foreign_keys = 0"
l_begin:        .ascii "BEGIN DEFERRED TRANSACTION"
l_savepoint:    .asciz "SAVEPOINT trans"
l_rbsavepoint:  .asciz "ROLLBACK TO SAVEPOINT trans"
l_memory:       .asciz ":memory:"
l_mode_mem:     .asciz "mode=memory"
l_file:         .asciz "file:"
l_true:         .asciz "true"
l_ptrue:        .asciz "(true)"
l_false:        .asciz "false"
l_pfalse:       .asciz "(false)"
l_null:         .asciz "null"
l_pnull:        .asciz "(null)"
l_emptyk:       .asciz "empty"
l_pempty:       .asciz "(empty)"
l_zero:         .asciz "0"
l_env_conn:     .asciz "DB_CONNECTION"
l_env_db:       .asciz "DB_DATABASE"
l_env_fk:       .asciz "DB_FOREIGN_KEYS"
# ConcurrencyErrorDetector's messages
l_cc1: .asciz "Deadlock found when trying to get lock"
l_cc2: .asciz "deadlock detected"
l_cc3: .asciz "The database file is locked"
l_cc4: .asciz "database is locked"
l_cc5: .asciz "database table is locked"
l_cc6: .asciz "A table in the database is locked"
l_cc7: .asciz "has been chosen as the deadlock victim"
l_cc8: .asciz "Lock wait timeout exceeded; try restarting transaction"
l_cc9: .asciz "WSREP detected deadlock/conflict and aborted the transaction. Try restarting the transaction"
l_cc10: .asciz "Record has changed since last read in table"
# method names (lower case)
lm_select:      .asciz "select"
lm_selectone:   .asciz "selectone"
lm_scalar:      .asciz "scalar"
lm_insert:      .asciz "insert"
lm_update:      .asciz "update"
lm_delete:      .asciz "delete"
lm_statement:   .asciz "statement"
lm_affecting:   .asciz "affectingstatement"
lm_unprepared:  .asciz "unprepared"
lm_transaction: .asciz "transaction"
lm_begin:       .asciz "begintransaction"
lm_commit:      .asciz "commit"
lm_rollback:    .asciz "rollback"
lm_level:       .asciz "transactionlevel"
lm_enablelog:   .asciz "enablequerylog"
lm_disablelog:  .asciz "disablequerylog"
lm_logging:     .asciz "logging"
lm_getlog:      .asciz "getquerylog"
lm_flushlog:    .asciz "flushquerylog"
lm_drivername:  .asciz "getdrivername"
lm_name:        .asciz "getname"
lm_dbname:      .asciz "getdatabasename"
lm_prefix:      .asciz "gettableprefix"
lm_connection:  .asciz "connection"

SECTION_CONST
    .p2align 3
l_methods:
    .quad lm_select, dm_select
    .quad lm_selectone, dm_select_one
    .quad lm_scalar, dm_scalar
    .quad lm_insert, dm_statement
    .quad lm_update, dm_affecting
    .quad lm_delete, dm_affecting
    .quad lm_statement, dm_statement
    .quad lm_affecting, dm_affecting
    .quad lm_unprepared, dm_unprepared
    .quad lm_transaction, dm_transaction
    .quad lm_begin, dm_begin
    .quad lm_commit, dm_commit
    .quad lm_rollback, dm_rollback
    .quad lm_level, dm_level
    .quad lm_enablelog, dm_enable_log
    .quad lm_disablelog, dm_disable_log
    .quad lm_logging, dm_logging
    .quad lm_getlog, dm_get_log
    .quad lm_flushlog, dm_flush_log
    .quad lm_drivername, dm_driver_name
    .quad lm_name, dm_name
    .quad lm_dbname, dm_db_name
    .quad lm_prefix, dm_prefix
    .quad 0, 0
l_concurrency:
    .quad l_cc1, l_cc2, l_cc3, l_cc4, l_cc5, l_cc6, l_cc7, l_cc8, l_cc9, l_cc10, 0

SECTION_TEXT

# ---------------------------------------------------------------------------
#  Method handler conventions: (t,a,b) handler(conn, argv, argc), entered
#  with DBH: rbx = conn, r12 = argv, r13 = argc, 128 bytes of locals at
#  [rsp]. Tails below LEAVE.
# ---------------------------------------------------------------------------
.macro DBH name
    .p2align 4
\name:
    ENTER 128
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
.endm

# argument i -> rdi, rsi, rdx (null when absent)
.macro DARG i
    cmp r13, (\i + 1)
    jb Lda0_\@
    mov rdi, qword ptr [r12 + (\i * 24)]
    mov rsi, qword ptr [r12 + (\i * 24 + 8)]
    mov rdx, qword ptr [r12 + (\i * 24 + 16)]
    jmp Lda1_\@
Lda0_\@:
    mov edi, V_NULL
    xor esi, esi
    xor edx, edx
Lda1_\@:
.endm

.macro THROW cls, msg
    LA rdi, \cls
    LA rsi, \msg
    call _core_val_throw
.endm

# call the driver's function at offset \off (CN_DRV of rbx); clobbers rax
.macro DCALL off
    mov rax, qword ptr [rbx + CN_DRV]
    call qword ptr [rax + \off]
.endm

# CN_TXN of rbx = max(0, CN_TXN - 1)
.macro DECTXN
    mov rax, qword ptr [rbx + CN_TXN]
    dec rax
    xor ecx, ecx
    test rax, rax
    cmovs rax, rcx
    mov qword ptr [rbx + CN_TXN], rax
.endm

    .p2align 4
Ld_null:
    mov eax, V_NULL
    xor edx, edx
    xor ecx, ecx
    LEAVE
Ld_bool:                            # rax = 0 / nonzero
    xor edx, edx
    test rax, rax
    setne dl
    mov eax, V_BOOL
    xor ecx, ecx
    LEAVE
Ld_int:                             # rax = n
    mov rdx, rax
    mov eax, V_INT
    xor ecx, ecx
    LEAVE
Ld_cstr:                            # rax = cstr
    mov rbx, rax
    mov rdi, rax
    call _core_str_len
    mov rcx, rax
    mov rdx, rbx
    mov eax, V_STR
    LEAVE
Ld_arr:                             # rax = ARR*
    mov rdx, rax
    mov eax, V_ARRAY
    xor ecx, ecx
    LEAVE

# ===========================================================================
#  Small helpers
# ===========================================================================

# (p, l) _database_cat(p1, l1, p2, l2) — a new arena string p1 + p2 (NUL after it)
FN _database_cat
    ENTER
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    lea rdi, [r12 + r14 + 1]
    call _core_arena_alloc
    test rax, rax
    jz 8f
    mov r15, rax
    mov rdi, rax
    mov rsi, rbx
    mov rdx, r12
    call _core_mem_copy
    mov rdi, rax
    mov rsi, r13
    mov rdx, r14
    call _core_mem_copy
    mov byte ptr [rax], 0
    mov rax, r15
    lea rdx, [r12 + r14]
    LEAVE
8:  LA rdi, l_e_oom
    call _core_val_set_error
    LA rax, l_empty
    xor edx, edx
    LEAVE

# (p, l) cat_cstr(p, l, cstr) — p + cstr
cat_cstr:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov rdi, rdx
    call _core_str_len
    mov rcx, rax
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call _database_cat
    pop r13
    pop r12
    pop rbx
    ret

# (p, l) cat_int(p, l, n) — p + decimal n
cat_int:
    push rbx
    push r12
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov edi, V_INT
    mov rsi, rdx
    xor edx, edx
    call _core_val_to_str
    mov rcx, rdx
    mov rdx, rax
    mov rdi, rbx
    mov rsi, r12
    call _database_cat
    add rsp, 8
    pop r12
    pop rbx
    ret

# bool ieq(ptr, len, lower_cstr) — ASCII case-insensitive (leaf; r8-r10)
ieq:
1:  movzx r8d, byte ptr [rdx]
    inc rdx
    test rsi, rsi
    jz 3f
    test r8d, r8d
    jz 4f
    movzx r9d, byte ptr [rdi]
    inc rdi
    dec rsi
    lea r10d, [r9 - 65]
    cmp r10d, 25
    ja 2f
    add r9d, 32
2:  cmp r9d, r8d
    jne 4f
    jmp 1b
3:  xor eax, eax
    test r8d, r8d
    sete al
    ret
4:  xor eax, eax
    ret

# bool contains(ptr, len, cstr, nocase) — does the slice contain cstr?
#   rbx ptr, r12 len, r13 cstr, r14 its length, r15 nocase, rcx offset
contains:
    ENTER
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r15, rcx
    mov rdi, rdx
    call _core_str_len
    mov r14, rax
    xor ecx, ecx                    # start offset
1:  lea r8, [rcx + r14]
    cmp r8, r12
    ja 8f
    xor r9d, r9d
2:  cmp r9, r14
    jae 9f
    lea r10, [rcx + r9]
    movzx eax, byte ptr [rbx + r10]
    movzx edx, byte ptr [r13 + r9]
    test r15, r15
    jz 3f
    lea r10d, [rax - 65]
    cmp r10d, 25
    ja 3f
    add eax, 32
3:  cmp eax, edx
    jne 4f
    inc r9
    jmp 2b
4:  inc rcx
    jmp 1b
8:  xor eax, eax
    LEAVE
9:  mov eax, 1
    LEAVE

# (ptr, len) | (0, 0) env(key_cstr) — the process environment first, then
# .env (Laravel's immutable Dotenv repository: real variables win)
env:
    push rbx
    mov rbx, rdi
    call _getenv
    test rax, rax
    jz 1f
    mov rbx, rax
    mov rdi, rax
    call _core_str_len
    mov rdx, rax
    mov rax, rbx
    jmp 9f
1:  mov rdi, rbx
    call _dotenv_env
    test rax, rax
    jnz 9f
    xor edx, edx
9:  pop rbx
    ret

# cstr heap_cstr(ptr, len) — a persistent copy
heap_cstr:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    lea rdi, [rsi + 1]
    call _core_heap_alloc
    test rax, rax
    jz 9f
    mov r13, rax
    mov rdi, rax
    mov rsi, rbx
    mov rdx, r12
    call _core_mem_copy
    mov byte ptr [rax], 0
    mov rax, r13
9:  pop r13
    pop r12
    pop rbx
    ret

# bool concurrency_error(msg_cstr) — ConcurrencyErrorDetector
concurrency_error:
    ENTER
    mov rbx, rdi
    call _core_str_len
    mov r12, rax
    LA r13, l_concurrency
1:  mov rdx, qword ptr [r13]
    add r13, 8
    test rdx, rdx
    jz 8f
    mov rdi, rbx
    mov rsi, r12
    xor ecx, ecx
    call contains
    test rax, rax
    jz 1b
    mov eax, 1
    LEAVE
8:  xor eax, eax
    LEAVE

# (t,a,b) bind_value(t,a,b) — prepareBindings (bool → int) + bindValues'
# PDO types: an int stays an int, null is NULL, everything else is bound
# as a string (PDO::PARAM_STR: a float as PHP prints it)
bind_value:
    cmp rdi, V_BOOL
    jne 1f
    mov rcx, rdx
    mov rdx, rsi
    mov eax, V_INT
    ret
1:  cmp rdi, V_INT
    jne 0f
    mov rcx, rdx
    mov rdx, rsi
    mov rax, rdi
    ret
0:  cmp rdi, V_NULL
    jg 2f
    mov eax, V_NULL
    xor edx, edx
    xor ecx, ecx
    ret
2:  sub rsp, 8
    call _core_val_to_str
    mov rcx, rdx
    mov rdx, rax
    mov eax, V_STR
    add rsp, 8
    ret

# ===========================================================================
#  Connections
# ===========================================================================

# CONN* _database_conn(name_ptr, name_len)
#   rbx/r12 name, r13 SQL block, r14 conn, r15 DB_FOREIGN_KEYS value;
#   [rsp] its length, [rsp + 8] the parsed setting
FN _database_conn
    ENTER 16
    mov rbx, rdi
    mov r12, rsi
    test r12, r12
    jnz 1f
    LA rdi, l_env_conn              # config('database.default')
    call env
    mov rbx, rax
    mov r12, rdx
    test rax, rax
    jnz 1f
    LA rbx, l_sqlite
    mov r12d, 6
1:  mov rdi, rbx
    mov rsi, r12
    LA rdx, l_sqlite
    call _core_slice_eq_cstr
    test rax, rax
    jz 80f
    TLDG r14, T_db_conn             # the thread's connection
    test r14, r14
    jnz 70f
    # --- the connection, configured as config/database.php's sqlite block
    mov edi, CN_SIZE
    call _core_heap_alloc
    test rax, rax
    jz 90f
    mov r14, rax
    LSTR rdi, "db.sqlite"           # the drivers registry (Drivers/sqlite.s registers it)
    call _core_driver_find
    test rax, rax
    jz 92f
    mov qword ptr [r14 + CN_DRV], rax
    LA rax, l_sqlite
    mov qword ptr [r14 + CN_NAME], rax
    LA rdi, l_env_db                # 'database' => env('DB_DATABASE',
    call env                        #   database_path('database.sqlite'))
    test rax, rax
    jnz 3f
    sub rsp, 1024
    mov rdi, rsp
    mov esi, 992
    call _platform_sys_getcwd
    test rax, rax
    jnz 2f
    mov rdi, rsp
    call _core_str_len
    mov rsi, rax
    mov rdi, rsp
    LA rdx, l_dbfile
    call cat_cstr
    add rsp, 1024
    jmp 3f
2:  add rsp, 1024
    lea rax, [rip + l_dbfile + 1]
    mov edx, 24
3:  mov rdi, rax
    mov rsi, rdx
    call heap_cstr
    test rax, rax
    jz 91f
    mov qword ptr [r14 + CN_DB], rax
    # 'foreign_key_constraints' => env('DB_FOREIGN_KEYS', true)
    mov qword ptr [r14 + CN_FK], 1
    LA rdi, l_env_fk
    call env
    test rax, rax
    jz 6f
    mov r15, rax
    mov qword ptr [rsp], rdx
    mov qword ptr [rsp + 8], 0
.irp word, l_false, l_pfalse, l_emptyk, l_pempty
    mov rdi, r15
    mov rsi, qword ptr [rsp]
    LA rdx, \word
    call ieq
    test rax, rax
    jnz 5f
.endr
    mov rdi, r15
    mov rsi, qword ptr [rsp]
    LA rdx, l_zero
    call _core_slice_eq_cstr
    test rax, rax
    jnz 5f
    cmp qword ptr [rsp], 0
    je 5f
    mov qword ptr [rsp + 8], -1
.irp word, l_null, l_pnull
    mov rdi, r15
    mov rsi, qword ptr [rsp]
    LA rdx, \word
    call ieq
    test rax, rax
    jnz 5f
.endr
    mov qword ptr [rsp + 8], 1
5:  mov rax, qword ptr [rsp + 8]
    mov qword ptr [r14 + CN_FK], rax
6:  TSTG r14, T_db_conn
70: mov rax, r14
    LEAVE
80: LA rdi, l_nc1                   # DatabaseManager::configuration()
    mov esi, 21
    mov rdx, rbx
    mov rcx, r12
    call _database_cat
    mov rdi, rax
    mov rsi, rdx
    LA rdx, l_nc2
    call cat_cstr
    mov rsi, rax
    LA rdi, l_exc_arg
    call _core_val_throw
    xor eax, eax
    LEAVE
91: mov rdi, r14
    call _core_heap_free
90: LA rdi, l_e_oom
    call _core_val_set_error
    xor eax, eax
    LEAVE
92: mov rdi, r14                    # no sqlite driver linked into this program
    call _core_heap_free                 # (ConnectionFactory::createConnector)
    LA rdi, l_exc_arg
    LSTR rsi, "Unsupported driver [sqlite]."
    call _core_val_throw
    xor eax, eax
    LEAVE

# err ensure_open(conn) — connect (SQLiteConnector::connect) when needed;
# 0, or 1 with the exception thrown
#   rbx conn, r12 handle, r13 database path, r14 its length
ensure_open:
    ENTER
    mov rbx, rdi
    mov r12, qword ptr [rbx + CN_H]
    test r12, r12
    jnz 5f
    mov r13, qword ptr [rbx + CN_DB]
    mov rdi, r13                    # in-memory databases: not supported
    LA rsi, l_memory
    call _core_str_cmp_eq
    test rax, rax
    jnz 82f
    mov rdi, r13
    call _core_str_len
    mov r14, rax
    mov rdi, r13
    mov rsi, r14
    LA rdx, l_mode_mem
    xor ecx, ecx
    call contains
    test rax, rax
    jnz 82f
    mov rdi, r13
    mov rsi, r14
    LA rdx, l_file
    call _core_slice_starts_cstr
    test rax, rax
    jnz 82f
    mov rdi, r13                    # realpath(): it must exist
    xor esi, esi
    call _access
    test rax, rax
    jnz 81f
    mov rdi, r13
    DCALL DRV_OPEN
    test rdx, rdx
    jnz 83f
    mov qword ptr [rbx + CN_H], rax
    mov r12, rax
5:  cmp qword ptr [rbx + CN_FRESH], 0   # this request's connector PRAGMAs
    jne 9f
    mov qword ptr [rbx + CN_FRESH], 1
    mov rax, qword ptr [rbx + CN_FK]
    test rax, rax
    js 9f
    LA rsi, l_fk1
    jnz 6f
    LA rsi, l_fk0
6:  mov rdi, r12
    mov edx, 23
    DCALL DRV_EXEC
    test rax, rax
    jnz 84f
9:  xor eax, eax
    LEAVE
81: LA rdi, l_ne1                   # SQLiteDatabaseDoesNotExistException
    mov esi, 23
    mov rdx, r13
    mov rcx, r14
    call _database_cat
    mov rdi, rax
    mov rsi, rdx
    LA rdx, l_ne2
    call cat_cstr
    mov rsi, rax
    LA rdi, l_exc_noexist
    call _core_val_throw
    mov eax, 1
    LEAVE
82: mov edx, DB_E_CANTOPEN
83: mov rdi, rdx                    # PDO's connect error
    DCALL DRV_OPENERR
    mov rsi, rax
    LA rdi, l_exc_pdo
    call _core_val_throw
    mov eax, 1
    LEAVE
84: mov rdi, rbx
    call pdo_throw
    mov eax, 1
    LEAVE

# void pdo_throw(conn) — a PDOException with the driver's last error
pdo_throw:
    push rbx
    mov rbx, rdi
    mov rdi, qword ptr [rbx + CN_H]
    DCALL DRV_ERROR
    mov rsi, rax
    LA rdi, l_exc_pdo
    call _core_val_throw
    pop rbx
    ret

# err pdo_exec(conn, sql, len) — PDO::exec; a failure is a PDOException
pdo_exec:
    push rbx
    mov rbx, rdi
    mov rdi, qword ptr [rbx + CN_H]
    DCALL DRV_EXEC
    test rax, rax
    jz 9f
    mov rdi, rbx
    call pdo_throw
    mov eax, 1
9:  pop rbx
    ret

# void _database_request_end() — as PHP ends a request: PDO's destructor rolls an
# open transaction back; the next request starts at level 0, without a
# query log, and runs the connector PRAGMAs again
FN _database_request_end
    TLDG rdi, T_db_conn
    test rdi, rdi
    jz 9f
    ENTER
    mov rbx, rdi
    mov r12, qword ptr [rbx + CN_H]
    test r12, r12
    jz 1f
    mov rdi, r12
    DCALL DRV_INTXN
    test rax, rax
    jz 1f
    mov rdi, r12
    DCALL DRV_ROLLBACK
1:  xor eax, eax
    mov qword ptr [rbx + CN_TXN], rax
    mov qword ptr [rbx + CN_LOG], rax
    mov qword ptr [rbx + CN_QLOG], rax
    mov qword ptr [rbx + CN_FRESH], rax
    LEAVE
9:  ret

# void _database_on_thread_exit(ctx) — HOOK_THREAD_EXIT (order 10, Database/registry.s):
# an exiting worker's connection is closed and freed before the SQL engine
# frees its per-thread state (its hook runs at order 20)
FN _database_on_thread_exit
    test rdi, rdi
    jz 9f
    lea rax, [rdi + T_db_conn]
    mov rdi, qword ptr [rax]
    mov qword ptr [rax], 0
    jmp _database_thread_exit
9:  ret

# void _database_thread_exit(conn) — the thread's SQL block is being freed
FN _database_thread_exit
    test rdi, rdi
    jz 9f
    ENTER
    mov rbx, rdi
    mov rdi, qword ptr [rbx + CN_H]
    test rdi, rdi
    jz 1f
    DCALL DRV_CLOSE
1:  mov rdi, qword ptr [rbx + CN_DB]
    call _core_heap_free
    mov rdi, rbx
    call _core_heap_free
    LEAVE
9:  ret

# ===========================================================================
#  Dispatch
# ===========================================================================

# (t,a,b) _database_facade(name_ptr, name_len, argv, argc) — DB::name(...): the
# DatabaseManager's connection() or a method of the default connection
FN _database_facade
    ENTER
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    LA rdx, lm_connection
    call ieq
    test rax, rax
    jz 2f
    xor edi, edi                    # DB::connection($name = null)
    xor esi, esi
    test r14, r14
    jz 1f
    cmp qword ptr [r13], V_NULL
    jle 1f
    mov rdi, qword ptr [r13]
    mov rsi, qword ptr [r13 + 8]
    mov rdx, qword ptr [r13 + 16]
    call _core_val_to_str
    mov rdi, rax
    mov rsi, rdx
1:  call _database_conn
    test rax, rax
    jz Ld_null
    mov rcx, rax
    mov eax, V_OBJECT
    mov edx, OBJ_DBCONN
    LEAVE
2:  xor edi, edi
    xor esi, esi
    call _database_conn
    test rax, rax
    jz Ld_null
    mov rdi, rax
    mov rsi, rbx
    mov rdx, r12
    mov rcx, r13
    mov r8, r14
    call dispatch
    LEAVE

# (t,a,b) _database_method(recv_slot, name_ptr, name_len, argv, argc)
FN _database_method
    mov rdi, qword ptr [rdi + 16]
    jmp dispatch

# (t,a,b) dispatch(conn, name_ptr, name_len, argv, argc)
#   rbx conn, r12/r13 name, r14 argv, r15 argc, [rsp] the method table entry
dispatch:
    ENTER 16
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    mov r15, r8
    LA rax, l_methods
    mov qword ptr [rsp], rax
1:  mov rax, qword ptr [rsp]
    mov rdx, qword ptr [rax]
    test rdx, rdx
    jz 8f
    mov rdi, r12
    mov rsi, r13
    call ieq
    test rax, rax
    jnz 2f
    add qword ptr [rsp], 16
    jmp 1b
2:  mov rax, qword ptr [rsp]
    mov rdi, rbx
    mov rsi, r14
    mov rdx, r15
    call qword ptr [rax + 8]
    LEAVE
8:  LA rdi, l_bm1                   # Macroable::__call
    mov esi, 45
    mov rdx, r12
    mov rcx, r13
    call _database_cat
    mov rdi, rax
    mov rsi, rdx
    LA rdx, l_bm2
    call cat_cstr
    mov rsi, rax
    LA rdi, l_exc_badm
    call _core_val_throw
    jmp Ld_null

# ===========================================================================
#  Running queries (Connection::run and its callbacks)
# ===========================================================================

# (t,a,b) db_run(conn, kind, argv, argc) — argv[0] the query, argv[1] the
# bindings (unprepared: none)
#   rbx conn, r12 kind, r13 argv, r14 argc (then: the statement),
#   r15 binding entry / column count; locals below
.equ R_Q, 0                         # the query (ptr, len)
.equ R_QL, 8
.equ R_B, 16                        # bindings ARR* or 0
.equ R_T0, 24                       # start time (µs)
.equ R_IDX, 32                      # the binding's parameter index
.equ R_ROWS, 40                     # select: the rows
.equ R_ROW, 48                      #   the row being built
.equ R_SLOT, 56                     #   its slot being filled
.equ R_N, 64                        # bindings left / column
.equ R_RT, 72                       # the result (type, a)
.equ R_RA, 80
db_run:
    ENTER 96
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    LA rax, l_empty
    mov qword ptr [rsp + R_Q], rax
    mov qword ptr [rsp + R_QL], 0
    test r14, r14
    jz 1f
    mov rdi, qword ptr [r13]
    mov rsi, qword ptr [r13 + 8]
    mov rdx, qword ptr [r13 + 16]
    call _core_val_to_str
    mov qword ptr [rsp + R_Q], rax
    mov qword ptr [rsp + R_QL], rdx
1:  mov qword ptr [rsp + R_B], 0
    cmp r12, K_UNPREPARED
    je 2f
    cmp r14, 2
    jb 2f
    cmp qword ptr [r13 + 24], V_ARRAY
    jne 2f
    mov rax, qword ptr [r13 + 32]
    mov qword ptr [rsp + R_B], rax
2:  mov rdi, rbx
    call ensure_open
    test rax, rax
    jnz 90f
    call _platform_now_us
    mov qword ptr [rsp + R_T0], rax
    cmp r12, K_UNPREPARED
    jne 10f
    # --- PDO::exec ---
    cmp qword ptr [rsp + R_QL], 0
    jne 3f
    THROW l_exc_value, l_e_exec
    jmp 90f
3:  mov rdi, qword ptr [rbx + CN_H]
    mov rsi, qword ptr [rsp + R_Q]
    mov rdx, qword ptr [rsp + R_QL]
    DCALL DRV_EXEC
    test rax, rax
    jnz 80f
    mov eax, V_BOOL
    mov edx, 1
    jmp 70f
    # --- prepare, bind, execute ---
10: cmp qword ptr [rsp + R_QL], 0
    jne 11f
    THROW l_exc_value, l_e_prepare
    jmp 90f
11: mov rdi, qword ptr [rbx + CN_H]
    mov rsi, qword ptr [rsp + R_Q]
    mov rdx, qword ptr [rsp + R_QL]
    DCALL DRV_PREPARE
    test rdx, rdx
    jnz 80f
    mov r14, rax                    # the statement
    test r14, r14
    jz 60f                          # blank text: no statement
    mov rax, qword ptr [rsp + R_B]  # bindings, in order
    test rax, rax
    jz 30f
    mov r15, qword ptr [rax + ARR_ENTRIES]
    mov rcx, qword ptr [rax + ARR_COUNT]
    mov qword ptr [rsp + R_N], rcx
12: cmp qword ptr [rsp + R_N], 0
    je 30f
    cmp qword ptr [r15 + ENT_KEY], V_INT
    jne 13f
    mov rax, qword ptr [r15 + ENT_KEY + 8]  # $key + 1
    inc rax
    mov qword ptr [rsp + R_IDX], rax
    jmp 15f
13: mov rax, qword ptr [r15 + ENT_KEY + 8]  # a name: ':' prepended unless there
    mov rdx, qword ptr [r15 + ENT_KEY + 16]
    test rdx, rdx
    jz 14f
    cmp byte ptr [rax], ':'
    je 14f
    mov rcx, rdx
    mov rdx, rax
    LA rdi, l_colon
    mov esi, 1
    call _database_cat
14: mov rsi, rax
    mov rdi, r14
    DCALL DRV_BINDNAME
    mov qword ptr [rsp + R_IDX], rax    # 0: SQLITE_RANGE below
15: mov rdi, qword ptr [r15 + ENT_VAL]
    mov rsi, qword ptr [r15 + ENT_VAL + 8]
    mov rdx, qword ptr [r15 + ENT_VAL + 16]
    call bind_value
    mov r8, rcx
    mov rcx, rdx
    mov rdx, rax
    mov rsi, qword ptr [rsp + R_IDX]
    mov rdi, r14
    DCALL DRV_BIND
    test rax, rax
    jnz 80f
    add r15, ENT_SIZE
    dec qword ptr [rsp + R_N]
    jmp 12b
30: cmp r12, K_SELECT
    jne 40f
    # --- select: fetchAll(PDO::FETCH_OBJ) ---
    mov edi, 4
    call _core_arr_new
    mov qword ptr [rsp + R_ROWS], rax
31: mov rdi, r14
    DCALL DRV_STEP
    cmp rax, DRV_ROW
    je 32f
    cmp rax, DRV_DONE
    jne 80f
    mov rdx, qword ptr [rsp + R_ROWS]
    mov eax, V_ARRAY
    jmp 70f
32: mov rdi, r14
    DCALL DRV_NCOL
    mov r15, rax
    mov rdi, rax
    call _core_arr_new
    or qword ptr [rax + ARR_FLAGS], ARRF_OBJECT  # a stdClass
    mov qword ptr [rsp + R_ROW], rax
    mov qword ptr [rsp + R_N], 0
33: mov rcx, qword ptr [rsp + R_N]
    cmp rcx, r15
    jae 34f
    mov rdi, r14
    mov rsi, rcx
    DCALL DRV_COLNAME
    mov rcx, rdx
    mov rdx, rax
    mov esi, V_STR
    mov rdi, qword ptr [rsp + R_ROW]
    call _core_arr_slot
    mov qword ptr [rsp + R_SLOT], rax
    mov rdi, r14
    mov rsi, qword ptr [rsp + R_N]
    DCALL DRV_COLUMN
    mov r8, qword ptr [rsp + R_SLOT]
    mov qword ptr [r8], rax
    mov qword ptr [r8 + 8], rdx
    mov qword ptr [r8 + 16], rcx
    inc qword ptr [rsp + R_N]
    jmp 33b
34: mov rdi, qword ptr [rsp + R_ROWS]
    call _core_arr_push
    mov qword ptr [rax], V_ARRAY
    mov rcx, qword ptr [rsp + R_ROW]
    mov qword ptr [rax + 8], rcx
    mov qword ptr [rax + 16], 0
    jmp 31b
    # --- statement / affectingStatement: execute() ---
40: mov rdi, r14
    DCALL DRV_STEP
    cmp rax, DRV_ROW
    je 41f
    cmp rax, DRV_DONE
    jne 80f
41: cmp r12, K_AFFECTING
    je 42f
    mov eax, V_BOOL
    mov edx, 1
    jmp 70f
42: mov rdi, qword ptr [rbx + CN_H] # rowCount()
    DCALL DRV_CHANGES
    mov rdx, rax
    mov eax, V_INT
    jmp 70f
60: # no statement (PDO prepares blank text to nothing): [], false, 0
    cmp r12, K_SELECT
    jne 61f
    mov edi, 1
    call _core_arr_new
    mov rdx, rax
    mov eax, V_ARRAY
    jmp 70f
61: mov eax, V_INT
    xor edx, edx
    cmp r12, K_AFFECTING
    je 70f
    mov eax, V_BOOL
70: mov qword ptr [rsp + R_RT], rax # the result; then logQuery()
    mov qword ptr [rsp + R_RA], rdx
    cmp qword ptr [rbx + CN_LOG], 0
    je 79f
    call _platform_now_us
    sub rax, qword ptr [rsp + R_T0]
    mov r8, rax
    mov rdi, rbx
    mov rsi, qword ptr [rsp + R_B]
    mov rdx, qword ptr [rsp + R_Q]
    mov rcx, qword ptr [rsp + R_QL]
    call log_query
79: mov rax, qword ptr [rsp + R_RT]
    mov rdx, qword ptr [rsp + R_RA]
    xor ecx, ecx
    LEAVE
80: mov rdi, rbx                    # runQueryCallback's QueryException
    mov rsi, qword ptr [rsp + R_Q]
    mov rdx, qword ptr [rsp + R_QL]
    mov rcx, qword ptr [rsp + R_B]
    call query_exception
90: mov eax, V_NULL
    xor edx, edx
    xor ecx, ecx
    LEAVE

# void log_query(conn, bindings ARR* | 0, query_ptr, query_len, elapsed_us)
# — ['query' => …, 'bindings' => …, 'time' => round(ms, 2), 'readWriteType' => 'write']
#   rbx conn, r12 bindings, r13/r14 query, r15 elapsed; [rsp] slot, [rsp+8] the entry
log_query:
    ENTER 16
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    mov r15, r8
    mov rdi, qword ptr [rbx + CN_QLOG]
    test rdi, rdi
    jnz 1f
    mov edi, 4
    call _core_arr_new
    mov qword ptr [rbx + CN_QLOG], rax
    mov rdi, rax
1:  call _core_arr_push
    mov qword ptr [rsp], rax
    mov edi, 4
    call _core_arr_new
    mov qword ptr [rsp + 8], rax
    mov rcx, qword ptr [rsp]
    mov qword ptr [rcx], V_ARRAY
    mov qword ptr [rcx + 8], rax
    mov qword ptr [rcx + 16], 0
    mov rdi, rax
    mov esi, V_STR
    LA rdx, l_k_query
    mov ecx, 5
    call _core_arr_slot
    mov qword ptr [rax], V_STR
    mov qword ptr [rax + 8], r13
    mov qword ptr [rax + 16], r14
    mov rdi, qword ptr [rsp + 8]
    mov esi, V_STR
    LA rdx, l_k_bindings
    mov ecx, 8
    call _core_arr_slot
    mov qword ptr [rsp], rax
    mov rcx, r12
    test rcx, rcx
    jnz 2f
    mov edi, 1
    call _core_arr_new
    mov rcx, rax
2:  mov qword ptr [rcx + ARR_OWNER], 0  # shared copy (copy-on-write)
    mov rax, qword ptr [rsp]
    mov qword ptr [rax], V_ARRAY
    mov qword ptr [rax + 8], rcx
    mov qword ptr [rax + 16], 0
    mov rdi, qword ptr [rsp + 8]
    mov esi, V_STR
    LA rdx, l_k_time
    mov ecx, 4
    call _core_arr_slot
    mov r8, rax
    lea rax, [r15 + 5]              # round(µs / 1000, 2)
    xor edx, edx
    mov ecx, 10
    div rcx
    cvtsi2sd xmm0, rax
    mov ecx, 100
    cvtsi2sd xmm1, rcx
    divsd xmm0, xmm1
    movq rcx, xmm0
    mov qword ptr [r8], V_FLOAT
    mov qword ptr [r8 + 8], rcx
    mov qword ptr [r8 + 16], 0
    mov rdi, qword ptr [rsp + 8]
    mov esi, V_STR
    LA rdx, l_k_rwt
    mov ecx, 13
    call _core_arr_slot
    mov qword ptr [rax], V_STR
    LA rcx, l_write
    mov qword ptr [rax + 8], rcx
    mov qword ptr [rax + 16], 5
    LEAVE

# void query_exception(conn, query_ptr, query_len, bindings ARR* | 0) —
# QueryException (UniqueConstraintViolationException for a UNIQUE
# failure): "<PDO message> (Connection: sqlite, Database: <database>,
# SQL: <query with each ? replaced by the next binding>)"
#   rbx conn, r12/r13 query, r14 bindings, r15 the PDO message
.equ QE_MLEN, 0                     # the message's length
.equ QE_NEXT, 8                     # next binding
.equ QE_SEG, 16                     # segment start
.equ QE_CUR, 24                     # cursor
.equ QE_P, 32                       # the text so far (ptr, len)
.equ QE_L, 40
query_exception:
    ENTER 48
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    mov rdi, qword ptr [rbx + CN_H]
    DCALL DRV_ERROR
    mov r15, rax                    # the PDO message
    mov rdi, rax
    call _core_str_len
    mov qword ptr [rsp + QE_MLEN], rax
    mov rdi, r15
    mov rsi, rax
    LA rdx, l_m_conn1
    call cat_cstr
    mov rdi, rax
    mov rsi, rdx
    mov rdx, qword ptr [rbx + CN_NAME]
    call cat_cstr
    mov rdi, rax
    mov rsi, rdx
    LA rdx, l_m_db
    call cat_cstr
    mov rdi, rax
    mov rsi, rdx
    mov rdx, qword ptr [rbx + CN_DB]
    call cat_cstr
    mov rdi, rax
    mov rsi, rdx
    LA rdx, l_m_sql
    call cat_cstr
    mov qword ptr [rsp + QE_P], rax
    mov qword ptr [rsp + QE_L], rdx
    # Str::replaceArray('?', prepareBindings($bindings), $sql)
    mov qword ptr [rsp + QE_NEXT], 0
    mov qword ptr [rsp + QE_SEG], 0
    mov qword ptr [rsp + QE_CUR], 0
1:  mov rcx, qword ptr [rsp + QE_CUR]
    cmp rcx, r13
    jae 5f
    cmp byte ptr [r12 + rcx], '?'
    je 2f
    inc qword ptr [rsp + QE_CUR]
    jmp 1b
2:  mov rdi, qword ptr [rsp + QE_P] # the segment before the '?'
    mov rsi, qword ptr [rsp + QE_L]
    mov rax, qword ptr [rsp + QE_SEG]
    lea rdx, [r12 + rax]
    sub rcx, rax
    call _database_cat
    mov qword ptr [rsp + QE_P], rax
    mov qword ptr [rsp + QE_L], rdx
    mov rax, qword ptr [rsp + QE_CUR]
    inc rax
    mov qword ptr [rsp + QE_CUR], rax
    mov qword ptr [rsp + QE_SEG], rax
    test r14, r14                   # array_shift($replace) ?? '?'
    jz 4f
    mov rax, qword ptr [rsp + QE_NEXT]
    cmp rax, qword ptr [r14 + ARR_COUNT]
    jae 4f
    imul r8, rax, ENT_SIZE
    add r8, qword ptr [r14 + ARR_ENTRIES]
    inc qword ptr [rsp + QE_NEXT]
    mov rdi, qword ptr [r8 + ENT_VAL]
    mov rsi, qword ptr [r8 + ENT_VAL + 8]
    mov rdx, qword ptr [r8 + ENT_VAL + 16]
    cmp rdi, V_NULL
    jle 4f
    cmp rdi, V_BOOL
    jne 3f
    mov edi, V_INT
3:  call _core_val_to_str
    mov rcx, rdx
    mov rdx, rax
    mov rdi, qword ptr [rsp + QE_P]
    mov rsi, qword ptr [rsp + QE_L]
    call _database_cat
    mov qword ptr [rsp + QE_P], rax
    mov qword ptr [rsp + QE_L], rdx
    jmp 1b
4:  mov rdi, qword ptr [rsp + QE_P]
    mov rsi, qword ptr [rsp + QE_L]
    LA rdx, l_qmark
    call cat_cstr
    mov qword ptr [rsp + QE_P], rax
    mov qword ptr [rsp + QE_L], rdx
    jmp 1b
5:  mov rdi, qword ptr [rsp + QE_P] # the rest, then ")"
    mov rsi, qword ptr [rsp + QE_L]
    mov rax, qword ptr [rsp + QE_SEG]
    lea rdx, [r12 + rax]
    mov rcx, r13
    sub rcx, rax
    call _database_cat
    mov rdi, rax
    mov rsi, rdx
    LA rdx, l_m_close
    call cat_cstr
    mov qword ptr [rsp + QE_P], rax
    mov rdi, r15                    # isUniqueConstraintError
    mov rsi, qword ptr [rsp + QE_MLEN]
    LA rdx, l_unique
    mov ecx, 1
    call contains
    LA rdi, l_exc_query
    LA rcx, l_exc_unique
    test rax, rax
    cmovnz rdi, rcx
    mov rsi, qword ptr [rsp + QE_P]
    call _core_val_throw
    LEAVE

# ===========================================================================
#  Methods
# ===========================================================================

DBH dm_select
    mov rdi, rbx
    mov esi, K_SELECT
    mov rdx, r12
    mov rcx, r13
    call db_run
    LEAVE

# selectOne(): array_shift(select())
DBH dm_select_one
    mov rdi, rbx
    mov esi, K_SELECT
    mov rdx, r12
    mov rcx, r13
    call db_run
    cmp rax, V_ARRAY
    jne Ld_null
    cmp qword ptr [rdx + ARR_COUNT], 0
    je Ld_null
    mov r8, qword ptr [rdx + ARR_ENTRIES]
    mov rax, qword ptr [r8 + ENT_VAL]
    mov rdx, qword ptr [r8 + ENT_VAL + 8]
    mov rcx, qword ptr [r8 + ENT_VAL + 16]
    LEAVE

# scalar(): the only column of the first row
DBH dm_scalar
    mov rdi, rbx
    mov esi, K_SELECT
    mov rdx, r12
    mov rcx, r13
    call db_run
    cmp rax, V_ARRAY
    jne Ld_null
    cmp qword ptr [rdx + ARR_COUNT], 0
    je Ld_null
    mov r8, qword ptr [rdx + ARR_ENTRIES]
    mov r8, qword ptr [r8 + ENT_VAL + 8]    # the row (stdClass)
    mov r9, qword ptr [r8 + ARR_COUNT]
    cmp r9, 1
    ja 1f
    test r9, r9
    jz Ld_null
    mov r8, qword ptr [r8 + ARR_ENTRIES]
    mov rax, qword ptr [r8 + ENT_VAL]
    mov rdx, qword ptr [r8 + ENT_VAL + 8]
    mov rcx, qword ptr [r8 + ENT_VAL + 16]
    LEAVE
1:  THROW l_exc_multi, l_empty
    jmp Ld_null

DBH dm_statement
    mov rdi, rbx
    mov esi, K_STATEMENT
    mov rdx, r12
    mov rcx, r13
    call db_run
    LEAVE

DBH dm_affecting
    mov rdi, rbx
    mov esi, K_AFFECTING
    mov rdx, r12
    mov rcx, r13
    call db_run
    LEAVE

DBH dm_unprepared
    mov rdi, rbx
    mov esi, K_UNPREPARED
    mov rdx, r12
    mov rcx, r13
    call db_run
    LEAVE

# --- transactions (ManagesTransactions) ------------------------------------

# err begin_transaction(conn) — createTransaction() + $transactions++
#   rbx conn, r12 level
begin_transaction:
    ENTER
    mov rbx, rdi
    mov r12, qword ptr [rbx + CN_TXN]
    test r12, r12
    jnz 1f
    mov rdi, rbx
    call ensure_open
    test rax, rax
    jnz 9f
    mov rdi, rbx                    # SQLiteConnection (PHP >= 8.4):
    LA rsi, l_begin                 # exec("BEGIN {$mode} TRANSACTION")
    mov edx, 26
    call pdo_exec
    test rax, rax
    jnz 9f
    jmp 2f
1:  LA rdi, l_savepoint             # compileSavepoint('trans'.($n + 1))
    mov esi, 15
    lea rdx, [r12 + 1]
    call cat_int
    mov rsi, rax
    mov rdi, rbx
    call pdo_exec
    test rax, rax
    jnz 9f
2:  inc r12
    mov qword ptr [rbx + CN_TXN], r12
    xor eax, eax
9:  LEAVE

# err pdo_commit(conn) — PDO::commit()
pdo_commit:
    ENTER
    mov rbx, rdi
    mov r12, qword ptr [rbx + CN_H]
    mov rdi, r12
    DCALL DRV_INTXN
    test rax, rax
    jnz 1f
    THROW l_exc_pdo, l_noactive
    mov eax, 1
    LEAVE
1:  mov rdi, r12
    DCALL DRV_COMMIT
    test rax, rax
    jz 9f
    mov rdi, rbx
    call pdo_throw
    mov eax, 1
9:  LEAVE

# err perform_rollback(conn, to_level)
perform_rollback:
    ENTER
    mov rbx, rdi
    mov r12, rsi
    mov r13, qword ptr [rbx + CN_H]
    test r12, r12
    jnz 2f
    test r13, r13                   # $pdo->rollBack() when in a transaction
    jz 8f
    mov rdi, r13
    DCALL DRV_INTXN
    test rax, rax
    jz 8f
    mov rdi, r13
    DCALL DRV_ROLLBACK
    test rax, rax
    jz 8f
    mov rdi, rbx
    call pdo_throw
    mov eax, 1
    LEAVE
2:  LA rdi, l_rbsavepoint           # compileSavepointRollBack('trans'.($to + 1))
    mov esi, 27
    lea rdx, [r12 + 1]
    call cat_int
    mov rsi, rax
    mov rdi, rbx
    call pdo_exec
    LEAVE
8:  xor eax, eax
    LEAVE

# err rollback_to(conn, to_level) — rollBack($toLevel)
rollback_to:
    ENTER
    mov rbx, rdi
    mov r12, rsi
    test r12, r12
    js 8f
    cmp r12, qword ptr [rbx + CN_TXN]
    jge 8f
    mov rdi, rbx
    mov rsi, r12
    call perform_rollback
    test rax, rax
    jnz 9f
    mov qword ptr [rbx + CN_TXN], r12
8:  xor eax, eax
9:  LEAVE

DBH dm_begin
    mov rdi, rbx
    call begin_transaction
    jmp Ld_null

DBH dm_commit
    cmp qword ptr [rbx + CN_TXN], 1
    jne 1f
    mov rdi, rbx
    call pdo_commit
    test rax, rax
    jnz Ld_null
1:  DECTXN
    jmp Ld_null

DBH dm_rollback
    DARG 0                          # $toLevel ??= $transactions - 1
    cmp rdi, V_NULL
    jle 1f
    call _core_val_to_int
    mov rsi, rax
    jmp 2f
1:  mov rsi, qword ptr [rbx + CN_TXN]
    dec rsi
2:  mov rdi, rbx
    call rollback_to
    jmp Ld_null

DBH dm_level
    mov rax, qword ptr [rbx + CN_TXN]
    jmp Ld_int

# transaction(Closure $callback, $attempts = 1)
#   locals: the callback, the connection object (the callback's argument),
#   a caught exception (class, message), attempts, attempt, "concurrency
#   error", the callback's result
.equ TX_CB, 0
.equ TX_OBJ, 24
.equ TX_EC, 48
.equ TX_EM, 56
.equ TX_ATT, 64
.equ TX_I, 72
.equ TX_CC, 80
.equ TX_R, 88
DBH dm_transaction
    DARG 0
    mov qword ptr [rsp + TX_CB], rdi
    mov qword ptr [rsp + TX_CB + 8], rsi
    mov qword ptr [rsp + TX_CB + 16], rdx
    mov qword ptr [rsp + TX_OBJ], V_OBJECT
    mov qword ptr [rsp + TX_OBJ + 8], OBJ_DBCONN
    mov qword ptr [rsp + TX_OBJ + 16], rbx
    mov qword ptr [rsp + TX_ATT], 1
    cmp r13, 2
    jb 1f
    DARG 1
    call _core_val_to_int
    mov qword ptr [rsp + TX_ATT], rax
1:  mov qword ptr [rsp + TX_I], 1
2:  mov rax, qword ptr [rsp + TX_I]
    cmp rax, qword ptr [rsp + TX_ATT]
    jg 80f                          # out of attempts: null
    mov rdi, rbx
    call begin_transaction
    test rax, rax
    jnz 90f
    mov rdi, qword ptr [rsp + TX_CB]    # $callback($this)
    mov rsi, qword ptr [rsp + TX_CB + 8]
    mov rdx, qword ptr [rsp + TX_CB + 16]
    lea rcx, [rsp + TX_OBJ]
    mov r8d, 1
    call _core_val_call
    mov qword ptr [rsp + TX_R], rax
    mov qword ptr [rsp + TX_R + 8], rdx
    mov qword ptr [rsp + TX_R + 16], rcx
    cmp qword ptr fs:[T_val_error], 0
    jne 30f
    # commit
    cmp qword ptr [rbx + CN_TXN], 1
    jne 20f
    mov rdi, rbx
    call pdo_commit
    test rax, rax
    jnz 40f
20: DECTXN
    mov rax, qword ptr [rsp + TX_R]
    mov rdx, qword ptr [rsp + TX_R + 8]
    mov rcx, qword ptr [rsp + TX_R + 16]
    LEAVE
30: # handleTransactionException: the exception is caught
    mov rax, qword ptr fs:[T_val_exc]
    mov qword ptr [rsp + TX_EC], rax
    mov rax, qword ptr fs:[T_val_error]
    mov qword ptr [rsp + TX_EM], rax
    call _core_val_clear_error
    mov rdi, qword ptr [rsp + TX_EM]
    call concurrency_error
    mov qword ptr [rsp + TX_CC], rax
    test rax, rax
    jz 31f
    mov rax, qword ptr [rbx + CN_TXN]
    cmp rax, 1
    jle 31f
    mov rdi, rbx                    # deadlock in a nested transaction
    lea rsi, [rax - 1]
    call perform_rollback
    call _core_val_clear_error           # (its failure is ignored)
    dec qword ptr [rbx + CN_TXN]
    LA rdi, l_exc_deadlock
    mov rsi, qword ptr [rsp + TX_EM]
    call _core_val_throw
    jmp 90f
31: mov rsi, qword ptr [rbx + CN_TXN]   # rollBack()
    dec rsi
    mov rdi, rbx
    call rollback_to
    test rax, rax
    jnz 90f                         # its exception replaces ours
    cmp qword ptr [rsp + TX_CC], 0
    je 32f
    mov rax, qword ptr [rsp + TX_I]
    cmp rax, qword ptr [rsp + TX_ATT]
    jge 32f
    inc qword ptr [rsp + TX_I]      # try again
    jmp 2b
32: mov rdi, qword ptr [rsp + TX_EC]    # throw $e
    mov rsi, qword ptr [rsp + TX_EM]
    test rdi, rdi
    jnz 33f
    mov rdi, rsi
    call _core_val_set_error
    jmp 90f
33: call _core_val_throw
    jmp 90f
40: # handleCommitTransactionException
    mov rax, qword ptr fs:[T_val_exc]
    mov qword ptr [rsp + TX_EC], rax
    mov rax, qword ptr fs:[T_val_error]
    mov qword ptr [rsp + TX_EM], rax
    DECTXN
    mov rdi, qword ptr [rsp + TX_EM]
    call concurrency_error
    test rax, rax
    jz 90f
    mov rax, qword ptr [rsp + TX_I]
    cmp rax, qword ptr [rsp + TX_ATT]
    jge 90f
    call _core_val_clear_error
    mov rdi, qword ptr [rbx + CN_H]
    DCALL DRV_INTXN
    test rax, rax
    jz 41f
    mov rdi, qword ptr [rbx + CN_H]
    DCALL DRV_ROLLBACK
41: inc qword ptr [rsp + TX_I]
    jmp 2b
80: jmp Ld_null
90: jmp Ld_null

# --- the query log ---------------------------------------------------------
DBH dm_enable_log
    mov qword ptr [rbx + CN_LOG], 1
    jmp Ld_null

DBH dm_disable_log
    mov qword ptr [rbx + CN_LOG], 0
    jmp Ld_null

DBH dm_logging
    mov rax, qword ptr [rbx + CN_LOG]
    jmp Ld_bool

DBH dm_get_log
    mov rax, qword ptr [rbx + CN_QLOG]
    test rax, rax
    jnz 1f
    mov edi, 1
    call _core_arr_new
    jmp Ld_arr
1:  mov qword ptr [rax + ARR_OWNER], 0  # the caller gets a copy
    jmp Ld_arr

DBH dm_flush_log
    mov qword ptr [rbx + CN_QLOG], 0
    jmp Ld_null

# --- configuration -----------------------------------------------------------
DBH dm_driver_name
    mov rax, qword ptr [rbx + CN_DRV]
    mov rax, qword ptr [rax + DRV_NAME]
    jmp Ld_cstr

DBH dm_name
    mov rax, qword ptr [rbx + CN_NAME]
    jmp Ld_cstr

DBH dm_db_name
    mov rax, qword ptr [rbx + CN_DB]
    jmp Ld_cstr

DBH dm_prefix
    LA rax, l_empty
    jmp Ld_cstr
