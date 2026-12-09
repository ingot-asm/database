<?php
// D5: transactions — levels, savepoints (trans2, trans3 …), rollBack to a
// level, transaction() with a closure (commit, rollback + rethrow, the
// connection as its argument, attempts), PDO's errors. Each line runs on a
// fresh connection: what a line leaves open is rolled back at its end.
DB::transactionLevel();
[DB::beginTransaction(), DB::transactionLevel(), DB::insert('insert into users (name, email) values (?, ?)', ['T', 't@example.com']), DB::commit(), DB::transactionLevel()];
DB::select('select name from users where email = ?', ['t@example.com']);
[DB::beginTransaction(), DB::insert('insert into users (name, email) values (?, ?)', ['R', 'r@example.com']), DB::rollBack(), DB::transactionLevel(), DB::select('select count(*) as n from users')];
[DB::beginTransaction(), DB::beginTransaction(), DB::transactionLevel(), DB::insert('insert into users (name, email) values (?, ?)', ['N', 'n@example.com']), DB::rollBack(), DB::transactionLevel(), DB::select('select count(*) as n from users'), DB::commit()];
[DB::beginTransaction(), DB::insert('insert into users (name, email) values (?, ?)', ['L1', 'l1@example.com']), DB::beginTransaction(), DB::insert('insert into users (name, email) values (?, ?)', ['L2', 'l2@example.com']), DB::beginTransaction(), DB::insert('insert into users (name, email) values (?, ?)', ['L3', 'l3@example.com']), DB::rollBack(1), DB::transactionLevel(), DB::commit(), DB::select('select name from users order by id')];
[DB::beginTransaction(), DB::insert('insert into users (name, email) values (?, ?)', ['Open', 'open@example.com']), DB::transactionLevel()];
DB::select('select count(*) as n from users where name = \'Open\'');
DB::commit();
DB::rollBack();
[DB::rollBack(5), DB::rollBack(-1), DB::transactionLevel()];
[DB::beginTransaction(), DB::rollBack(0), DB::transactionLevel()];
DB::transaction(fn () => DB::select('select 1 as a'));
DB::transaction(fn ($c) => [$c->transactionLevel(), $c->getName()]);
DB::transaction(fn () => DB::insert('insert into users (name, email) values (?, ?)', ['Tx', 'tx@example.com']));
DB::select('select name from users where name = \'Tx\'');
DB::transaction(fn () => [DB::insert('insert into users (name, email) values (?, ?)', ['Gone', 'gone@example.com']), DB::select('bogus')]);
DB::select('select count(*) as n from users where name = \'Gone\'');
DB::transaction(fn () => 1 / 0);
DB::transaction(fn () => DB::transaction(fn () => DB::transactionLevel()));
DB::transaction(fn () => [DB::insert('insert into users (name, email) values (?, ?)', ['Outer', 'outer@example.com']), DB::transactionLevel()], 3);
DB::transaction(fn () => DB::select('bogus'), 3);
DB::transaction(fn () => 1, 0);
[DB::beginTransaction(), DB::statement('commit'), DB::commit()];
[DB::beginTransaction(), DB::beginTransaction(), DB::statement('rollback'), DB::rollBack()];
[DB::statement('begin'), DB::beginTransaction()];
[DB::beginTransaction(), DB::statement('begin')];
[DB::statement('begin'), DB::insert('insert into users (name, email) values (?, ?)', ['Raw', 'raw@example.com']), DB::statement('commit'), DB::scalar('select count(*) from users where name = \'Raw\'')];
DB::connection()->transaction(fn ($c) => $c->scalar('select count(*) from posts'));
