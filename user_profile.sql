SET @profile_photo_column_exists = (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'users'
      AND COLUMN_NAME = 'profile_photo'
);
SET @profile_photo_migration = IF(
    @profile_photo_column_exists = 0,
    'ALTER TABLE users ADD COLUMN profile_photo VARCHAR(64) DEFAULT NULL AFTER district_id',
    'SELECT 1'
);
PREPARE profile_photo_migration_stmt FROM @profile_photo_migration;
EXECUTE profile_photo_migration_stmt;
DEALLOCATE PREPARE profile_photo_migration_stmt;
