// ============================================================================
//  Illuminate\Database\Connection (AArch64) — the DB facade and connection
//  objects over a PDO-like driver (DRIVER, db.inc; the sqlite driver is
//  Database/Drivers). Contract: framework/View/ENGINE.md, "Database
//  connection (D5)"; Laravel's source of truth: Connection.php,
//  Concerns/ManagesTransactions.php, QueryException.php,
//  Connectors/SQLiteConnector.php.
//
//    (t,a,b) _database_facade(name_ptr, name_len, argv, argc)   DB::<name>(...)
//    (t,a,b) _database_method(recv_slot, name_ptr, name_len, argv, argc)
//                                      a method of a connection object
//    CONN*   _database_conn(name_ptr, name_len)   the thread's connection (len 0 =
//                                      the default); 0 + an exception when
//                                      the name is not configured
//    void    _database_request_end()         roll back what the request left open,
//                                      reset the per-request state
//    void    _database_thread_exit(conn)     close and free (the thread is ending)
//    void    _database_on_thread_exit(ctx)   HOOK_THREAD_EXIT: _database_thread_exit of ctx's connection
//    (p, l)  _database_cat(p1, l1, p2, l2)   arena concatenation, NUL-terminated
//
//  One connection per thread (T_db_conn, database/tvars.inc), opened at
//  its first query and kept across requests, like a persistent PDO; its
//  connector PRAGMAs run again at the first query of every request (Laravel
//  connects per request). Errors are PHP exceptions (_core_val_throw): the class
//  and message Laravel throws.
// ============================================================================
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
// ConcurrencyErrorDetector's messages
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
// method names (lower case)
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

// ---------------------------------------------------------------------------
//  Method handler conventions: (t,a,b) handler(conn, argv, argc), entered
//  with DBH: x19 = conn, x20 = argv, x21 = argc. Tails below LEAVE.
// ---------------------------------------------------------------------------
.macro DBH name
.p2align 2
\name:
    ENTER
    mov x19, x0
    mov x20, x1
    mov x21, x2
.endm

// argument i -> x0, x1, x2 (null when absent)
.macro DARG i
    cmp x21, #(\i + 1)
    b.lo Lda0_\@
    ldp x0, x1, [x20, #(\i * 24)]
    ldr x2, [x20, #(\i * 24 + 16)]
    b Lda1_\@
Lda0_\@:
    mov x0, #V_NULL
    mov x1, #0
    mov x2, #0
Lda1_\@:
.endm

.macro THROW cls, msg
    LA x0, \cls
    LA x1, \msg
    bl _core_val_throw
.endm

// x9 = the driver's function at offset \off (CN_DRV of x19)
.macro DRVF off
    ldr x9, [x19, #CN_DRV]
    ldr x9, [x9, #\off]
.endm

.p2align 2
Ld_null:
    mov x0, #V_NULL
    mov x1, #0
    mov x2, #0
    LEAVE
Ld_bool:                            // x0 = 0 / nonzero
    cmp x0, #0
    cset x1, ne
    mov x0, #V_BOOL
    mov x2, #0
    LEAVE
Ld_int:                             // x0 = n
    mov x1, x0
    mov x0, #V_INT
    mov x2, #0
    LEAVE
Ld_cstr:                            // x0 = cstr
    mov x19, x0
    bl _core_str_len
    mov x2, x0
    mov x1, x19
    mov x0, #V_STR
    LEAVE
Ld_arr:                             // x0 = ARR*
    mov x1, x0
    mov x0, #V_ARRAY
    mov x2, #0
    LEAVE

// ===========================================================================
//  Small helpers
// ===========================================================================

// (p, l) _database_cat(p1, l1, p2, l2) — a new arena string p1 + p2 (NUL after it)
FN _database_cat
    ENTER
    mov x19, x0
    mov x20, x1
    mov x21, x2
    mov x22, x3
    add x0, x20, x22
    add x0, x0, #1
    bl _core_arena_alloc
    cbz x0, 8f
    mov x23, x0
    mov x1, x19
    mov x2, x20
    bl _core_mem_copy
    mov x1, x21
    mov x2, x22
    bl _core_mem_copy
    strb wzr, [x0]
    mov x0, x23
    add x1, x20, x22
    LEAVE
8:  LA x0, l_e_oom
    bl _core_val_set_error
    LA x0, l_empty
    mov x1, #0
    LEAVE

// (p, l) cat_cstr(p, l, cstr) — p + cstr
cat_cstr:
    stp x29, x30, [sp, #-48]!
    mov x29, sp
    stp x0, x1, [sp, #16]
    str x2, [sp, #32]
    mov x0, x2
    bl _core_str_len
    mov x3, x0
    ldp x0, x1, [sp, #16]
    ldr x2, [sp, #32]
    bl _database_cat
    ldp x29, x30, [sp], #48
    ret

// (p, l) cat_int(p, l, n) — p + decimal n
cat_int:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    stp x0, x1, [sp, #16]
    mov x1, x2
    mov x0, #V_INT
    mov x2, #0
    bl _core_val_to_str
    mov x2, x0
    mov x3, x1
    ldp x0, x1, [sp, #16]
    bl _database_cat
    ldp x29, x30, [sp], #32
    ret

// bool ieq(ptr, len, lower_cstr) — ASCII case-insensitive (leaf)
ieq:
1:  ldrb w4, [x2], #1
    cbz x1, 3f
    cbz w4, 4f
    ldrb w3, [x0], #1
    sub x1, x1, #1
    sub w5, w3, #65
    cmp w5, #25
    b.hi 2f
    add w3, w3, #32
2:  cmp w3, w4
    b.ne 4f
    b 1b
3:  cmp w4, #0
    cset x0, eq
    ret
4:  mov x0, #0
    ret

// bool contains(ptr, len, cstr, nocase) — does the slice contain cstr?
contains:
    ENTER
    mov x19, x0
    mov x20, x1
    mov x21, x2
    mov x24, x3
    mov x0, x21
    bl _core_str_len
    mov x22, x0
    mov x23, #0                     // start offset
1:  add x9, x23, x22
    cmp x9, x20
    b.hi 8f
    mov x10, #0
2:  cmp x10, x22
    b.hs 9f
    add x11, x23, x10
    ldrb w12, [x19, x11]
    ldrb w13, [x21, x10]
    cbz x24, 3f
    sub w14, w12, #65
    cmp w14, #25
    b.hi 3f
    add w12, w12, #32
3:  cmp w12, w13
    b.ne 4f
    add x10, x10, #1
    b 2b
4:  add x23, x23, #1
    b 1b
8:  mov x0, #0
    LEAVE
9:  mov x0, #1
    LEAVE

// (ptr, len) | (0, 0) env(key_cstr) — the process environment first, then
// .env (Laravel's immutable Dotenv repository: real variables win)
env:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    str x19, [sp, #16]
    mov x19, x0
    bl _getenv
    cbz x0, 1f
    mov x19, x0
    bl _core_str_len
    mov x1, x0
    mov x0, x19
    b 9f
1:  mov x0, x19
    bl _dotenv_env
    cbnz x0, 9f
    mov x1, #0
9:  ldr x19, [sp, #16]
    ldp x29, x30, [sp], #32
    ret

// cstr heap_cstr(ptr, len) — a persistent copy
heap_cstr:
    stp x29, x30, [sp, #-48]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    mov x19, x0
    mov x20, x1
    add x0, x1, #1
    bl _core_heap_alloc
    cbz x0, 9f
    str x0, [sp, #32]
    mov x1, x19
    mov x2, x20
    bl _core_mem_copy
    strb wzr, [x0]
    ldr x0, [sp, #32]
9:  ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #48
    ret

// bool concurrency_error(msg_cstr) — ConcurrencyErrorDetector
concurrency_error:
    ENTER
    mov x19, x0
    bl _core_str_len
    mov x20, x0
    LA x21, l_concurrency
1:  ldr x2, [x21], #8
    cbz x2, 8f
    mov x0, x19
    mov x1, x20
    mov x3, #0
    bl contains
    cbz x0, 1b
    mov x0, #1
    LEAVE
8:  mov x0, #0
    LEAVE

// (t,a,b) bind_value(t,a,b) — prepareBindings (bool → int) + bindValues'
// PDO types: an int stays an int, null is NULL, everything else is bound
// as a string (PDO::PARAM_STR: a float as PHP prints it)
bind_value:
    cmp x0, #V_BOOL
    b.ne 1f
    mov x0, #V_INT
    ret
1:  cmp x0, #V_INT
    b.eq 9f
    cmp x0, #V_NULL
    b.gt 2f
    mov x0, #V_NULL
    mov x1, #0
    mov x2, #0
9:  ret
2:  stp x29, x30, [sp, #-16]!
    mov x29, sp
    bl _core_val_to_str
    mov x2, x1
    mov x1, x0
    mov x0, #V_STR
    ldp x29, x30, [sp], #16
    ret

// ===========================================================================
//  Connections
// ===========================================================================

// CONN* _database_conn(name_ptr, name_len)
FN _database_conn
    ENTER
    mov x19, x0
    mov x20, x1
    cbnz x20, 1f
    LA x0, l_env_conn               // config('database.default')
    bl env
    mov x19, x0
    mov x20, x1
    cbnz x0, 1f
    LA x19, l_sqlite
    mov x20, #6
1:  mov x0, x19
    mov x1, x20
    LA x2, l_sqlite
    bl _core_slice_eq_cstr
    cbz x0, 80f
    TLDG x22, T_db_conn             // the thread's connection
    cbnz x22, 70f
    // --- the connection, configured as config/database.php's sqlite block
    mov x0, #CN_SIZE
    bl _core_heap_alloc
    cbz x0, 90f
    mov x22, x0
    LSTR x0, "db.sqlite"            // the drivers registry (Drivers/sqlite.s registers it)
    bl _core_driver_find
    cbz x0, 92f
    str x0, [x22, #CN_DRV]
    LA x9, l_sqlite
    str x9, [x22, #CN_NAME]
    LA x0, l_env_db                 // 'database' => env('DB_DATABASE',
    bl env                          //   database_path('database.sqlite'))
    cbnz x0, 3f
    sub sp, sp, #1024
    mov x0, sp
    mov x1, #992
    bl _platform_sys_getcwd
    cbnz x0, 2f
    mov x0, sp
    bl _core_str_len
    mov x1, x0
    mov x0, sp
    LA x2, l_dbfile
    bl cat_cstr
    add sp, sp, #1024
    b 3f
2:  add sp, sp, #1024
    LA x0, l_dbfile + 1
    mov x1, #24
3:  bl heap_cstr
    cbz x0, 91f
    str x0, [x22, #CN_DB]
    // 'foreign_key_constraints' => env('DB_FOREIGN_KEYS', true)
    mov x9, #1
    str x9, [x22, #CN_FK]
    LA x0, l_env_fk
    bl env
    cbz x0, 6f
    mov x23, x0
    mov x24, x1
    mov x25, #0
    LA x2, l_false
    bl ieq
    cbnz x0, 5f
    mov x0, x23
    mov x1, x24
    LA x2, l_pfalse
    bl ieq
    cbnz x0, 5f
    mov x0, x23
    mov x1, x24
    LA x2, l_emptyk
    bl ieq
    cbnz x0, 5f
    mov x0, x23
    mov x1, x24
    LA x2, l_pempty
    bl ieq
    cbnz x0, 5f
    mov x0, x23
    mov x1, x24
    LA x2, l_zero
    bl _core_slice_eq_cstr
    cbnz x0, 5f
    cbz x24, 5f
    mov x25, #-1
    mov x0, x23
    mov x1, x24
    LA x2, l_null
    bl ieq
    cbnz x0, 5f
    mov x0, x23
    mov x1, x24
    LA x2, l_pnull
    bl ieq
    cbnz x0, 5f
    mov x25, #1
5:  str x25, [x22, #CN_FK]
6:  TSTG x22, T_db_conn, x9
70: mov x0, x22
    LEAVE
80: LA x0, l_nc1                    // DatabaseManager::configuration()
    mov x1, #21
    mov x2, x19
    mov x3, x20
    bl _database_cat
    LA x2, l_nc2
    bl cat_cstr
    mov x1, x0
    LA x0, l_exc_arg
    bl _core_val_throw
    mov x0, #0
    LEAVE
91: mov x0, x22
    bl _core_heap_free
90: LA x0, l_e_oom
    bl _core_val_set_error
    mov x0, #0
    LEAVE
92: mov x0, x22                     // no sqlite driver linked into this program
    bl _core_heap_free                   // (ConnectionFactory::createConnector)
    LA x0, l_exc_arg
    LSTR x1, "Unsupported driver [sqlite]."
    bl _core_val_throw
    mov x0, #0
    LEAVE

// err ensure_open(conn) — connect (SQLiteConnector::connect) when needed;
// 0, or 1 with the exception thrown
ensure_open:
    ENTER
    mov x19, x0
    ldr x20, [x19, #CN_H]
    cbnz x20, 5f
    ldr x21, [x19, #CN_DB]
    mov x0, x21                     // in-memory databases: not supported
    LA x1, l_memory
    bl _core_str_cmp_eq
    cbnz x0, 82f
    mov x0, x21
    bl _core_str_len
    mov x22, x0
    mov x0, x21
    mov x1, x22
    LA x2, l_mode_mem
    mov x3, #0
    bl contains
    cbnz x0, 82f
    mov x0, x21
    mov x1, x22
    LA x2, l_file
    bl _core_slice_starts_cstr
    cbnz x0, 82f
    mov x0, x21                     // realpath(): it must exist
    mov x1, #0
    bl _access
    cbnz x0, 81f
    DRVF DRV_OPEN
    mov x0, x21
    blr x9
    cbnz x1, 83f
    str x0, [x19, #CN_H]
    mov x20, x0
5:  ldr x9, [x19, #CN_FRESH]        // this request's connector PRAGMAs
    cbnz x9, 9f
    mov x9, #1
    str x9, [x19, #CN_FRESH]
    ldr x9, [x19, #CN_FK]
    tbnz x9, #63, 9f
    LA x1, l_fk1
    cbnz x9, 6f
    LA x1, l_fk0
6:  mov x0, x20
    mov x2, #23
    DRVF DRV_EXEC
    blr x9
    cbnz x0, 84f
9:  mov x0, #0
    LEAVE
81: LA x0, l_ne1                    // SQLiteDatabaseDoesNotExistException
    mov x1, #23
    mov x2, x21
    mov x3, x22
    bl _database_cat
    LA x2, l_ne2
    bl cat_cstr
    mov x1, x0
    LA x0, l_exc_noexist
    bl _core_val_throw
    mov x0, #1
    LEAVE
82: mov x1, #DB_E_CANTOPEN
83: DRVF DRV_OPENERR                // PDO's connect error
    mov x0, x1
    blr x9
    mov x1, x0
    LA x0, l_exc_pdo
    bl _core_val_throw
    mov x0, #1
    LEAVE
84: mov x0, x19
    bl pdo_throw
    mov x0, #1
    LEAVE

// void pdo_throw(conn) — a PDOException with the driver's last error
pdo_throw:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    str x19, [sp, #16]
    mov x19, x0
    DRVF DRV_ERROR
    ldr x0, [x19, #CN_H]
    blr x9
    mov x1, x0
    LA x0, l_exc_pdo
    bl _core_val_throw
    ldr x19, [sp, #16]
    ldp x29, x30, [sp], #32
    ret

// err pdo_exec(conn, sql, len) — PDO::exec; a failure is a PDOException
pdo_exec:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    str x19, [sp, #16]
    mov x19, x0
    DRVF DRV_EXEC
    ldr x0, [x19, #CN_H]
    blr x9
    cbz x0, 9f
    mov x0, x19
    bl pdo_throw
    mov x0, #1
9:  ldr x19, [sp, #16]
    ldp x29, x30, [sp], #32
    ret

// void _database_request_end() — as PHP ends a request: PDO's destructor rolls an
// open transaction back; the next request starts at level 0, without a
// query log, and runs the connector PRAGMAs again
FN _database_request_end
    TLDG x0, T_db_conn
    cbz x0, 9f
    ENTER
    mov x19, x0
    ldr x20, [x19, #CN_H]
    cbz x20, 1f
    DRVF DRV_INTXN
    mov x0, x20
    blr x9
    cbz x0, 1f
    DRVF DRV_ROLLBACK
    mov x0, x20
    blr x9
1:  str xzr, [x19, #CN_TXN]
    str xzr, [x19, #CN_LOG]
    str xzr, [x19, #CN_QLOG]
    str xzr, [x19, #CN_FRESH]
    LEAVE
9:  ret

// void _database_on_thread_exit(ctx) — HOOK_THREAD_EXIT (order 10, Database/registry.s):
// an exiting worker's connection is closed and freed before the SQL engine
// frees its per-thread state (its hook runs at order 20)
FN _database_on_thread_exit
    cbz x0, 9f
    mov x9, x0
    ldr x0, [x9, #T_db_conn]
    str xzr, [x9, #T_db_conn]
    b _database_thread_exit
9:  ret

// void _database_thread_exit(conn) — the thread's SQL block is being freed
FN _database_thread_exit
    cbz x0, 9f
    ENTER
    mov x19, x0
    ldr x0, [x19, #CN_H]
    cbz x0, 1f
    DRVF DRV_CLOSE
    blr x9
1:  ldr x0, [x19, #CN_DB]
    bl _core_heap_free
    mov x0, x19
    bl _core_heap_free
    LEAVE
9:  ret

// ===========================================================================
//  Dispatch
// ===========================================================================

// (t,a,b) _database_facade(name_ptr, name_len, argv, argc) — DB::name(...): the
// DatabaseManager's connection() or a method of the default connection
FN _database_facade
    ENTER
    mov x19, x0
    mov x20, x1
    mov x21, x2
    mov x22, x3
    LA x2, lm_connection
    bl ieq
    cbz x0, 2f
    mov x0, #0                      // DB::connection($name = null)
    mov x1, #0
    cbz x22, 1f
    ldr x9, [x21]
    cmp x9, #V_NULL
    b.le 1f
    ldp x0, x1, [x21]
    ldr x2, [x21, #16]
    bl _core_val_to_str
1:  bl _database_conn
    cbz x0, Ld_null
    mov x2, x0
    mov x0, #V_OBJECT
    mov x1, #OBJ_DBCONN
    LEAVE
2:  mov x0, #0
    mov x1, #0
    bl _database_conn
    cbz x0, Ld_null
    mov x1, x19
    mov x2, x20
    mov x3, x21
    mov x4, x22
    bl dispatch
    LEAVE

// (t,a,b) _database_method(recv_slot, name_ptr, name_len, argv, argc)
FN _database_method
    ldr x0, [x0, #16]
    b dispatch

// (t,a,b) dispatch(conn, name_ptr, name_len, argv, argc)
dispatch:
    ENTER
    mov x19, x0
    mov x20, x1
    mov x21, x2
    mov x22, x3
    mov x23, x4
    LA x24, l_methods
1:  ldr x2, [x24]
    cbz x2, 8f
    mov x0, x20
    mov x1, x21
    bl ieq
    cbnz x0, 2f
    add x24, x24, #16
    b 1b
2:  ldr x9, [x24, #8]
    mov x0, x19
    mov x1, x22
    mov x2, x23
    blr x9
    LEAVE
8:  LA x0, l_bm1                    // Macroable::__call
    mov x1, #45
    mov x2, x20
    mov x3, x21
    bl _database_cat
    LA x2, l_bm2
    bl cat_cstr
    mov x1, x0
    LA x0, l_exc_badm
    bl _core_val_throw
    b Ld_null

// ===========================================================================
//  Running queries (Connection::run and its callbacks)
// ===========================================================================

// (t,a,b) db_run(conn, kind, argv, argc) — argv[0] the query, argv[1] the
// bindings (unprepared: none)
//   x19 conn  x20 kind  x21 argv  x22 argc  x23/x24 query  x25 bindings ARR*
//   x26 statement   [sp] start time, result slot at [sp, #16]
db_run:
    ENTER
    sub sp, sp, #48
    mov x19, x0
    mov x20, x1
    mov x21, x2
    mov x22, x3
    LA x23, l_empty
    mov x24, #0
    cbz x22, 1f
    ldp x0, x1, [x21]
    ldr x2, [x21, #16]
    bl _core_val_to_str
    mov x23, x0
    mov x24, x1
1:  mov x25, #0
    cmp x20, #K_UNPREPARED
    b.eq 2f
    cmp x22, #2
    b.lo 2f
    ldr x9, [x21, #24]
    cmp x9, #V_ARRAY
    b.ne 2f
    ldr x25, [x21, #32]
2:  mov x0, x19
    bl ensure_open
    cbnz x0, 90f
    bl _platform_now_us
    str x0, [sp]
    cmp x20, #K_UNPREPARED
    b.ne 10f
    // --- PDO::exec ---
    cbnz x24, 3f
    THROW l_exc_value, l_e_exec
    b 90f
3:  DRVF DRV_EXEC
    ldr x0, [x19, #CN_H]
    mov x1, x23
    mov x2, x24
    blr x9
    cbnz x0, 80f
    mov x9, #V_BOOL
    mov x10, #1
    b 70f
    // --- prepare, bind, execute ---
10: cbnz x24, 11f
    THROW l_exc_value, l_e_prepare
    b 90f
11: DRVF DRV_PREPARE
    ldr x0, [x19, #CN_H]
    mov x1, x23
    mov x2, x24
    blr x9
    cbnz x1, 80f
    mov x26, x0
    cbz x26, 60f                    // blank text: no statement
    cbz x25, 30f                    // bindings, in order
    ldr x27, [x25, #ARR_ENTRIES]
    ldr x28, [x25, #ARR_COUNT]
12: cbz x28, 30f
    ldr x9, [x27, #ENT_KEY]
    cmp x9, #V_INT
    b.ne 13f
    ldr x9, [x27, #ENT_KEY + 8]     // $key + 1
    add x9, x9, #1
    str x9, [sp, #8]
    b 15f
13: ldp x0, x1, [x27, #ENT_KEY + 8] // a name: ':' prepended unless there
    cbz x1, 14f
    ldrb w9, [x0]
    cmp w9, #':'
    b.eq 14f
    mov x2, x0
    mov x3, x1
    LA x0, l_colon
    mov x1, #1
    bl _database_cat
14: mov x2, x1
    mov x1, x0
    mov x0, x26
    DRVF DRV_BINDNAME
    blr x9
    str x0, [sp, #8]                // 0: SQLITE_RANGE below
15: ldp x0, x1, [x27, #ENT_VAL]
    ldr x2, [x27, #ENT_VAL + 16]
    bl bind_value
    mov x4, x2
    mov x3, x1
    mov x2, x0
    ldr x1, [sp, #8]
    mov x0, x26
    DRVF DRV_BIND
    blr x9
    cbnz x0, 80f
    add x27, x27, #ENT_SIZE
    sub x28, x28, #1
    b 12b
30: cmp x20, #K_SELECT
    b.ne 40f
    // --- select: fetchAll(PDO::FETCH_OBJ) ---
    mov x0, #4
    bl _core_arr_new
    str x0, [sp, #16]
31: mov x0, x26
    DRVF DRV_STEP
    blr x9
    cmp x0, #DRV_ROW
    b.eq 32f
    cmp x0, #DRV_DONE
    b.ne 80f
    ldr x10, [sp, #16]
    mov x9, #V_ARRAY
    b 70f
32: mov x0, x26
    DRVF DRV_NCOL
    blr x9
    mov x27, x0
    bl _core_arr_new
    ldr x9, [x0, #ARR_FLAGS]        // a stdClass
    orr x9, x9, #ARRF_OBJECT
    str x9, [x0, #ARR_FLAGS]
    str x0, [sp, #24]
    mov x28, #0
33: cmp x28, x27
    b.hs 34f
    mov x0, x26
    mov x1, x28
    DRVF DRV_COLNAME
    blr x9
    mov x3, x1
    mov x2, x0
    mov x1, #V_STR
    ldr x0, [sp, #24]
    bl _core_arr_slot
    str x0, [sp, #32]
    mov x0, x26
    mov x1, x28
    DRVF DRV_COLUMN
    blr x9
    ldr x9, [sp, #32]
    stp x0, x1, [x9]
    str x2, [x9, #16]
    add x28, x28, #1
    b 33b
34: ldr x0, [sp, #16]
    bl _core_arr_push
    mov x9, #V_ARRAY
    ldr x10, [sp, #24]
    stp x9, x10, [x0]
    str xzr, [x0, #16]
    b 31b
    // --- statement / affectingStatement: execute() ---
40: mov x0, x26
    DRVF DRV_STEP
    blr x9
    cmp x0, #DRV_ROW
    b.eq 41f
    cmp x0, #DRV_DONE
    b.ne 80f
41: cmp x20, #K_AFFECTING
    b.eq 42f
    mov x9, #V_BOOL
    mov x10, #1
    b 70f
42: DRVF DRV_CHANGES                // rowCount()
    ldr x0, [x19, #CN_H]
    blr x9
    mov x10, x0
    mov x9, #V_INT
    b 70f
60: // no statement (PDO prepares blank text to nothing): [], false, 0
    cmp x20, #K_SELECT
    b.ne 61f
    mov x0, #1
    bl _core_arr_new
    mov x10, x0
    mov x9, #V_ARRAY
    b 70f
61: mov x9, #V_INT
    mov x10, #0
    cmp x20, #K_AFFECTING
    b.eq 70f
    mov x9, #V_BOOL
70: stp x9, x10, [sp, #16]          // the result; then logQuery()
    ldr x9, [x19, #CN_LOG]
    cbz x9, 79f
    bl _platform_now_us
    ldr x9, [sp]
    sub x0, x0, x9
    mov x1, x25
    mov x2, x23
    mov x3, x24
    mov x4, x0
    mov x0, x19
    bl log_query
79: ldp x0, x1, [sp, #16]
    mov x2, #0
    add sp, sp, #48
    LEAVE
80: mov x0, x19                     // runQueryCallback's QueryException
    mov x1, x23
    mov x2, x24
    mov x3, x25
    bl query_exception
90: mov x0, #V_NULL
    mov x1, #0
    mov x2, #0
    add sp, sp, #48
    LEAVE

// void log_query(conn, bindings ARR* | 0, query_ptr, query_len, elapsed_us)
// — ['query' => …, 'bindings' => …, 'time' => round(ms, 2), 'readWriteType' => 'write']
log_query:
    ENTER
    mov x19, x0
    mov x20, x1
    mov x21, x2
    mov x22, x3
    mov x23, x4
    ldr x0, [x19, #CN_QLOG]
    cbnz x0, 1f
    mov x0, #4
    bl _core_arr_new
    str x0, [x19, #CN_QLOG]
1:  bl _core_arr_push
    mov x24, x0
    mov x0, #4
    bl _core_arr_new
    mov x25, x0
    mov x9, #V_ARRAY
    stp x9, x25, [x24]
    str xzr, [x24, #16]
    mov x0, x25
    mov x1, #V_STR
    LA x2, l_k_query
    mov x3, #5
    bl _core_arr_slot
    mov x9, #V_STR
    stp x9, x21, [x0]
    str x22, [x0, #16]
    mov x0, x25
    mov x1, #V_STR
    LA x2, l_k_bindings
    mov x3, #8
    bl _core_arr_slot
    mov x26, x0
    mov x9, x20
    cbnz x9, 2f
    mov x0, #1
    bl _core_arr_new
    mov x9, x0
2:  str xzr, [x9, #ARR_OWNER]       // shared copy (copy-on-write)
    mov x10, #V_ARRAY
    stp x10, x9, [x26]
    str xzr, [x26, #16]
    mov x0, x25
    mov x1, #V_STR
    LA x2, l_k_time
    mov x3, #4
    bl _core_arr_slot
    add x9, x23, #5                 // round(µs / 1000, 2)
    mov x10, #10
    udiv x9, x9, x10
    ucvtf d0, x9
    mov x10, #100
    ucvtf d1, x10
    fdiv d0, d0, d1
    fmov x9, d0
    mov x10, #V_FLOAT
    stp x10, x9, [x0]
    str xzr, [x0, #16]
    mov x0, x25
    mov x1, #V_STR
    LA x2, l_k_rwt
    mov x3, #13
    bl _core_arr_slot
    mov x9, #V_STR
    LA x10, l_write
    stp x9, x10, [x0]
    mov x9, #5
    str x9, [x0, #16]
    LEAVE

// void query_exception(conn, query_ptr, query_len, bindings ARR* | 0) —
// QueryException (UniqueConstraintViolationException for a UNIQUE
// failure): "<PDO message> (Connection: sqlite, Database: <database>,
// SQL: <query with each ? replaced by the next binding>)"
query_exception:
    ENTER
    sub sp, sp, #16
    mov x19, x0
    mov x20, x1
    mov x21, x2
    mov x22, x3
    DRVF DRV_ERROR
    ldr x0, [x19, #CN_H]
    blr x9
    mov x23, x0                     // the PDO message
    bl _core_str_len
    mov x24, x0
    mov x0, x23
    mov x1, x24
    LA x2, l_m_conn1
    bl cat_cstr
    ldr x2, [x19, #CN_NAME]
    bl cat_cstr
    LA x2, l_m_db
    bl cat_cstr
    ldr x2, [x19, #CN_DB]
    bl cat_cstr
    LA x2, l_m_sql
    bl cat_cstr
    stp x0, x1, [sp]
    // Str::replaceArray('?', prepareBindings($bindings), $sql)
    mov x25, #0                     // next binding
    mov x26, #0                     // segment start
    mov x27, #0                     // cursor
1:  cmp x27, x21
    b.hs 5f
    ldrb w9, [x20, x27]
    cmp w9, #'?'
    b.eq 2f
    add x27, x27, #1
    b 1b
2:  ldp x0, x1, [sp]                // the segment before the '?'
    add x2, x20, x26
    sub x3, x27, x26
    bl _database_cat
    stp x0, x1, [sp]
    add x27, x27, #1
    mov x26, x27
    cbz x22, 4f                     // array_shift($replace) ?? '?'
    ldr x9, [x22, #ARR_COUNT]
    cmp x25, x9
    b.hs 4f
    ldr x10, [x22, #ARR_ENTRIES]
    mov x11, #ENT_SIZE
    madd x10, x25, x11, x10
    add x25, x25, #1
    ldp x0, x1, [x10, #ENT_VAL]
    ldr x2, [x10, #ENT_VAL + 16]
    cmp x0, #V_NULL
    b.le 4f
    cmp x0, #V_BOOL
    b.ne 3f
    mov x0, #V_INT
3:  bl _core_val_to_str
    mov x2, x0
    mov x3, x1
    ldp x0, x1, [sp]
    bl _database_cat
    stp x0, x1, [sp]
    b 1b
4:  ldp x0, x1, [sp]
    LA x2, l_qmark
    bl cat_cstr
    stp x0, x1, [sp]
    b 1b
5:  ldp x0, x1, [sp]                // the rest, then ")"
    add x2, x20, x26
    sub x3, x21, x26
    bl _database_cat
    LA x2, l_m_close
    bl cat_cstr
    mov x25, x0
    mov x0, x23                     // isUniqueConstraintError
    mov x1, x24
    LA x2, l_unique
    mov x3, #1
    bl contains
    LA x9, l_exc_query
    LA x10, l_exc_unique
    cmp x0, #0
    csel x0, x10, x9, ne
    mov x1, x25
    bl _core_val_throw
    add sp, sp, #16
    LEAVE

// ===========================================================================
//  Methods
// ===========================================================================

DBH dm_select
    mov x0, x19
    mov x1, #K_SELECT
    mov x2, x20
    mov x3, x21
    bl db_run
    LEAVE

// selectOne(): array_shift(select())
DBH dm_select_one
    mov x0, x19
    mov x1, #K_SELECT
    mov x2, x20
    mov x3, x21
    bl db_run
    cmp x0, #V_ARRAY
    b.ne Ld_null
    ldr x9, [x1, #ARR_COUNT]
    cbz x9, Ld_null
    ldr x9, [x1, #ARR_ENTRIES]
    ldp x0, x1, [x9, #ENT_VAL]
    ldr x2, [x9, #ENT_VAL + 16]
    LEAVE

// scalar(): the only column of the first row
DBH dm_scalar
    mov x0, x19
    mov x1, #K_SELECT
    mov x2, x20
    mov x3, x21
    bl db_run
    cmp x0, #V_ARRAY
    b.ne Ld_null
    ldr x9, [x1, #ARR_COUNT]
    cbz x9, Ld_null
    ldr x9, [x1, #ARR_ENTRIES]
    ldr x9, [x9, #ENT_VAL + 8]      // the row (stdClass)
    ldr x10, [x9, #ARR_COUNT]
    cmp x10, #1
    b.hi 1f
    cbz x10, Ld_null
    ldr x9, [x9, #ARR_ENTRIES]
    ldp x0, x1, [x9, #ENT_VAL]
    ldr x2, [x9, #ENT_VAL + 16]
    LEAVE
1:  THROW l_exc_multi, l_empty
    b Ld_null

DBH dm_statement
    mov x0, x19
    mov x1, #K_STATEMENT
    mov x2, x20
    mov x3, x21
    bl db_run
    LEAVE

DBH dm_affecting
    mov x0, x19
    mov x1, #K_AFFECTING
    mov x2, x20
    mov x3, x21
    bl db_run
    LEAVE

DBH dm_unprepared
    mov x0, x19
    mov x1, #K_UNPREPARED
    mov x2, x20
    mov x3, x21
    bl db_run
    LEAVE

// --- transactions (ManagesTransactions) ------------------------------------

// err begin_transaction(conn) — createTransaction() + $transactions++
begin_transaction:
    ENTER
    mov x19, x0
    ldr x20, [x19, #CN_TXN]
    cbnz x20, 1f
    mov x0, x19
    bl ensure_open
    cbnz x0, 9f
    mov x0, x19                     // SQLiteConnection (PHP >= 8.4):
    LA x1, l_begin                  // exec("BEGIN {$mode} TRANSACTION")
    mov x2, #26
    bl pdo_exec
    cbnz x0, 9f
    b 2f
1:  LA x0, l_savepoint              // compileSavepoint('trans'.($n + 1))
    mov x1, #15
    add x2, x20, #1
    bl cat_int
    mov x2, x1
    mov x1, x0
    mov x0, x19
    bl pdo_exec
    cbnz x0, 9f
2:  add x20, x20, #1
    str x20, [x19, #CN_TXN]
    mov x0, #0
9:  LEAVE

// err pdo_commit(conn) — PDO::commit()
pdo_commit:
    ENTER
    mov x19, x0
    ldr x20, [x19, #CN_H]
    DRVF DRV_INTXN
    mov x0, x20
    blr x9
    cbnz x0, 1f
    THROW l_exc_pdo, l_noactive
    mov x0, #1
    LEAVE
1:  DRVF DRV_COMMIT
    mov x0, x20
    blr x9
    cbz x0, 9f
    mov x0, x19
    bl pdo_throw
    mov x0, #1
9:  LEAVE

// err perform_rollback(conn, to_level)
perform_rollback:
    ENTER
    mov x19, x0
    mov x20, x1
    ldr x21, [x19, #CN_H]
    cbnz x20, 2f
    cbz x21, 8f                     // $pdo->rollBack() when in a transaction
    DRVF DRV_INTXN
    mov x0, x21
    blr x9
    cbz x0, 8f
    DRVF DRV_ROLLBACK
    mov x0, x21
    blr x9
    cbz x0, 8f
    mov x0, x19
    bl pdo_throw
    mov x0, #1
    LEAVE
2:  LA x0, l_rbsavepoint            // compileSavepointRollBack('trans'.($to + 1))
    mov x1, #27
    add x2, x20, #1
    bl cat_int
    mov x2, x1
    mov x1, x0
    mov x0, x19
    bl pdo_exec
    LEAVE
8:  mov x0, #0
    LEAVE

// err rollback_to(conn, to_level) — rollBack($toLevel)
rollback_to:
    ENTER
    mov x19, x0
    mov x20, x1
    tbnz x20, #63, 8f
    ldr x9, [x19, #CN_TXN]
    cmp x20, x9
    b.ge 8f
    mov x0, x19
    mov x1, x20
    bl perform_rollback
    cbnz x0, 9f
    str x20, [x19, #CN_TXN]
8:  mov x0, #0
9:  LEAVE

DBH dm_begin
    mov x0, x19
    bl begin_transaction
    b Ld_null

DBH dm_commit
    ldr x9, [x19, #CN_TXN]
    cmp x9, #1
    b.ne 1f
    mov x0, x19
    bl pdo_commit
    cbnz x0, Ld_null
1:  ldr x9, [x19, #CN_TXN]
    subs x9, x9, #1
    csel x9, xzr, x9, lt
    str x9, [x19, #CN_TXN]
    b Ld_null

DBH dm_rollback
    ldr x9, [x19, #CN_TXN]          // $toLevel ??= $transactions - 1
    sub x1, x9, #1
    DARG 0
    cmp x0, #V_NULL
    b.le 1f
    bl _core_val_to_int
    mov x1, x0
    b 2f
1:  ldr x9, [x19, #CN_TXN]
    sub x1, x9, #1
2:  mov x0, x19
    bl rollback_to
    b Ld_null

DBH dm_level
    ldr x0, [x19, #CN_TXN]
    b Ld_int

// transaction(Closure $callback, $attempts = 1)
//   x22 attempts  x23 attempt  x24/x25/x26 the callback's result
//   [sp] the callback, [sp, #24] the connection object, [sp, #48] a caught
//   exception (class, message)
DBH dm_transaction
    sub sp, sp, #64
    DARG 0
    stp x0, x1, [sp]
    str x2, [sp, #16]
    mov x9, #V_OBJECT
    mov x10, #OBJ_DBCONN
    stp x9, x10, [sp, #24]
    str x19, [sp, #40]
    mov x22, #1
    cmp x21, #2
    b.lo 1f
    DARG 1
    bl _core_val_to_int
    mov x22, x0
1:  mov x23, #1
2:  cmp x23, x22
    b.gt 80f                        // out of attempts: null
    mov x0, x19
    bl begin_transaction
    cbnz x0, 90f
    ldp x0, x1, [sp]                // $callback($this)
    ldr x2, [sp, #16]
    add x3, sp, #24
    mov x4, #1
    bl _core_val_call
    mov x24, x0
    mov x25, x1
    mov x26, x2
    TLDG x9, T_val_error
    cbnz x9, 30f
    // commit
    ldr x9, [x19, #CN_TXN]
    cmp x9, #1
    b.ne 20f
    mov x0, x19
    bl pdo_commit
    cbnz x0, 40f
20: ldr x9, [x19, #CN_TXN]
    subs x9, x9, #1
    csel x9, xzr, x9, lt
    str x9, [x19, #CN_TXN]
    mov x0, x24
    mov x1, x25
    mov x2, x26
    add sp, sp, #64
    LEAVE
30: // handleTransactionException: the exception is caught
    TLDG x9, T_val_exc
    TLDG x10, T_val_error
    stp x9, x10, [sp, #48]
    bl _core_val_clear_error
    ldr x0, [sp, #56]
    bl concurrency_error
    mov x27, x0
    cbz x27, 31f
    ldr x9, [x19, #CN_TXN]
    cmp x9, #1
    b.le 31f
    mov x0, x19                     // deadlock in a nested transaction
    sub x1, x9, #1
    bl perform_rollback
    bl _core_val_clear_error             // (its failure is ignored)
    ldr x9, [x19, #CN_TXN]
    sub x9, x9, #1
    str x9, [x19, #CN_TXN]
    LA x0, l_exc_deadlock
    ldr x1, [sp, #56]
    bl _core_val_throw
    b 90f
31: ldr x9, [x19, #CN_TXN]          // rollBack()
    sub x1, x9, #1
    mov x0, x19
    bl rollback_to
    cbnz x0, 90f                    // its exception replaces ours
    cbz x27, 32f
    cmp x23, x22
    b.ge 32f
    add x23, x23, #1                // try again
    b 2b
32: ldp x0, x1, [sp, #48]           // throw $e
    cbnz x0, 33f
    mov x0, x1
    bl _core_val_set_error
    b 90f
33: bl _core_val_throw
    b 90f
40: // handleCommitTransactionException
    TLDG x9, T_val_exc
    TLDG x10, T_val_error
    stp x9, x10, [sp, #48]
    ldr x9, [x19, #CN_TXN]
    subs x9, x9, #1
    csel x9, xzr, x9, lt
    str x9, [x19, #CN_TXN]
    ldr x0, [sp, #56]
    bl concurrency_error
    cbz x0, 90f
    cmp x23, x22
    b.ge 90f
    bl _core_val_clear_error
    ldr x0, [x19, #CN_H]
    DRVF DRV_INTXN
    blr x9
    cbz x0, 41f
    ldr x0, [x19, #CN_H]
    DRVF DRV_ROLLBACK
    blr x9
41: add x23, x23, #1
    b 2b
80: add sp, sp, #64
    b Ld_null
90: add sp, sp, #64
    b Ld_null

// --- the query log ---------------------------------------------------------
DBH dm_enable_log
    mov x9, #1
    str x9, [x19, #CN_LOG]
    b Ld_null

DBH dm_disable_log
    str xzr, [x19, #CN_LOG]
    b Ld_null

DBH dm_logging
    ldr x0, [x19, #CN_LOG]
    b Ld_bool

DBH dm_get_log
    ldr x0, [x19, #CN_QLOG]
    cbnz x0, 1f
    mov x0, #1
    bl _core_arr_new
    b Ld_arr
1:  str xzr, [x0, #ARR_OWNER]       // the caller gets a copy
    b Ld_arr

DBH dm_flush_log
    str xzr, [x19, #CN_QLOG]
    b Ld_null

// --- configuration -----------------------------------------------------------
DBH dm_driver_name
    ldr x9, [x19, #CN_DRV]
    ldr x0, [x9, #DRV_NAME]
    b Ld_cstr

DBH dm_name
    ldr x0, [x19, #CN_NAME]
    b Ld_cstr

DBH dm_db_name
    ldr x0, [x19, #CN_DB]
    b Ld_cstr

DBH dm_prefix
    LA x0, l_empty
    b Ld_cstr
