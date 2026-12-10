<?php
// D5: insert / update / delete / statement / affectingStatement / unprepared
// and their results; constraint failures (QueryException,
// UniqueConstraintViolationException); foreign keys are on (the connector).
DB::insert('insert into users (name, email) values (?, ?)', ['Linus', 'linus@example.com']);
DB::select('select id, name from users order by id');
DB::update('update posts set views = views + ? where user_id = ?', [1, 1]);
DB::update('update posts set views = views where id = ?', [99]);
DB::delete('delete from posts where id = ?', [4]);
DB::delete('delete from posts where id = ?', [4]);
DB::statement('create table tags (id integer primary key, name text unique not null)');
DB::statement('drop table if exists nope');
DB::affectingStatement('insert into tags (name) values (?), (?), (?)', ['a', 'b', 'c']);
DB::affectingStatement('select 1');
DB::statement('select * from users');
DB::statement(' ');
DB::update(' ');
DB::unprepared('create table u (a); insert into u values (1); insert into u values (2)');
DB::select('select * from u');
DB::unprepared('insert into u values (3); bogus; insert into u values (4)');
DB::select('select * from u');
DB::unprepared('  ;; ');
DB::unprepared('');
DB::insert('insert into users (name, email) values (?, ?)', ['Dup', 'ada@example.com']);
DB::insert('insert into users (name) values (?)', ['No Email']);
DB::insert('insert into posts (user_id, title, slug, body) values (?, ?, ?, ?)', [99, 't', 's', 'b']);
DB::delete('delete from users where id = ?', [1]);
DB::select('select id, user_id from posts order by id');
DB::insert('insert into users (name, email) values (?, ?)', ['x?y', null]);
DB::insert('insert into nope values (?, ?, ?, ?, ?, ?)', [null, true, false, 1.5, 'x?y', 7]);
DB::insert('insert into nope values (:a)', ['a' => 1]);
DB::update('update users set name = ? where id = ?', ['Changed', 2]);
DB::select('select name from users where id = 2');
DB::statement('pragma foreign_keys');
DB::select('pragma foreign_keys');
DB::unprepared('pragma foreign_keys = off; insert into posts (user_id, title, slug, body) values (42, \'t\', \'s\', \'b\')');
DB::select('select count(*) as n from posts where user_id = 42');
