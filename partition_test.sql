LOAD ducklake;
LOAD httpfs;

CALL enable_logging(storage="stdout", level="error");

-- generate test data
CREATE TABLE dummy (ts timestamptz, value REAL, bar_id BIGINT, foo_id BIGINT);
INSERT INTO dummy VALUES
  (now() - INTERVAL 2 minutes, 0.66, 2, 1),
  (now() - INTERVAL 1 minute, 0.75, 2, 1),
  (now(), 0.522, 2, 1),
  (now() - INTERVAL 2 minutes, 0.9, 1, 1),
  (now() - INTERVAL 1 minute, 0.7, 1, 1),
  (now(), 0.512, 1, 1),
  (now() - INTERVAL 2 minutes, 0.1, 1, 2),
  (now() - INTERVAL 1 minute, 0.3, 1, 2),
  (now(), 0.5, 1, 2);

COPY dummy TO 'dummy' (FORMAT parquet, PARTITION_BY (foo_id, bar_id), OVERWRITE_OR_IGNORE);

DROP TABLE dummy;

ATTACH 'ducklake:partition_test.ducklake' AS partition_test
    (DATA_PATH 'tmp_always_empty');

USE partition_test;

CREATE TABLE dummy (ts timestamptz, value REAL, bar_id BIGINT, foo_id BIGINT);
ALTER TABLE dummy SET PARTITIONED BY (foo_id, bar_id);
CALL ducklake_add_data_files('partition_test', 'dummy', 'dummy/foo_id=1/bar_id=1/data_0.parquet', hive_partitioning=true);
CALL ducklake_add_data_files('partition_test', 'dummy', 'dummy/foo_id=1/bar_id=2/data_0.parquet', hive_partitioning=true);
CALL ducklake_add_data_files('partition_test', 'dummy', 'dummy/foo_id=2/bar_id=1/data_0.parquet', hive_partitioning=true);

select * from dummy;
