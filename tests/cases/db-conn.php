<?php
// D5: the connection object, the facade's DatabaseManager methods, the query
// log (its time is not deterministic: tested by type), unknown connections
// and methods.
DB::connection()->getName();
DB::connection('sqlite')->getName();
[DB::getDriverName(), DB::getName(), DB::getTablePrefix(), DB::transactionLevel(), DB::logging()];
DB::getDatabaseName();
DB::connection()->getDatabaseName();
DB::connection('mysql');
DB::connection('nope')->select('select 1');
DB::nosuch();
DB::connection()->nosuch(1);
json_encode(DB::connection());
[DB::enableQueryLog(), DB::logging(), DB::disableQueryLog(), DB::logging()];
DB::getQueryLog();
[DB::enableQueryLog(), DB::select('select ? as a', [1]), DB::insert('insert into users (name, email) values (:n, :e)', ['n' => 'Q', 'e' => 'q@example.com']), array_map(fn ($q) => [$q['query'], $q['bindings'], $q['readWriteType'], is_float($q['time'])], DB::getQueryLog())];
[DB::enableQueryLog(), DB::select('select 1'), DB::flushQueryLog(), DB::getQueryLog()];
[DB::enableQueryLog(), DB::select('select 1'), count(DB::getQueryLog()), DB::disableQueryLog(), DB::select('select 2'), count(DB::getQueryLog())];
[DB::enableQueryLog(), DB::select('bogus'), DB::getQueryLog()];
[DB::enableQueryLog(), DB::unprepared('select 1; select 2'), array_map(fn ($q) => $q['query'], DB::getQueryLog())];
[DB::enableQueryLog(), DB::transaction(fn () => DB::select('select 3 as x')), array_map(fn ($q) => $q['query'], DB::getQueryLog())];
DB::connection()->connection();
