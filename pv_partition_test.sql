LOAD ducklake;
LOAD httpfs;

CALL enable_logging(storage="stdout", level="error");

ATTACH 'ducklake:pv_partition.ducklake' AS pv_partition
    (DATA_PATH 'tmp_always_empty');

USE pv_partition;

CREATE TABLE pv_partition.pvdata AS SELECT * FROM read_parquet('pvdata/system_id=2/year=2010/month=1/day=21/*.parquet', hive_partitioning=true) WITH NO DATA;
ALTER TABLE pv_partition.pvdata SET PARTITIONED BY (system_id, year, month, day);
CALL ducklake_add_data_files('pv_partition', 'pvdata', 'pvdata/system_id=2/year=2010/month=1/day=21/*.parquet', hive_partitioning=true);

select * from pv_partition;
