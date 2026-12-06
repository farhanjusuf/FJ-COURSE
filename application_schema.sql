CREATE TABLE IF NOT EXISTS regions_provinces (
    id VARCHAR(20) NOT NULL,
    name VARCHAR(150) NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS regions_regencies (
    id VARCHAR(20) NOT NULL,
    province_id VARCHAR(20) NOT NULL,
    name VARCHAR(150) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_regions_regencies_id_province (id, province_id),
    KEY idx_regions_regencies_province (province_id),
    CONSTRAINT fk_regions_regencies_province
        FOREIGN KEY (province_id) REFERENCES regions_provinces (id)
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS regions_districts (
    id VARCHAR(20) NOT NULL,
    regency_id VARCHAR(20) NOT NULL,
    name VARCHAR(150) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_regions_districts_id_regency (id, regency_id),
    KEY idx_regions_districts_regency (regency_id),
    CONSTRAINT fk_regions_districts_regency
        FOREIGN KEY (regency_id) REFERENCES regions_regencies (id)
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS users (
    id INT NOT NULL AUTO_INCREMENT,
    username VARCHAR(100) NOT NULL,
    role ENUM('student', 'admin') NOT NULL DEFAULT 'student',
    birth_date DATE DEFAULT NULL,
    password_hash VARCHAR(255) NOT NULL,
    province_id VARCHAR(20) DEFAULT NULL,
    regency_id VARCHAR(20) DEFAULT NULL,
    district_id VARCHAR(20) DEFAULT NULL,
    profile_photo VARCHAR(64) DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_users_username (username),
    KEY idx_users_province (province_id),
    KEY idx_users_regency_province (regency_id, province_id),
    KEY idx_users_district_regency (district_id, regency_id),
    CONSTRAINT fk_users_district_regency
        FOREIGN KEY (district_id, regency_id)
        REFERENCES regions_districts (id, regency_id),
    CONSTRAINT fk_users_province
        FOREIGN KEY (province_id) REFERENCES regions_provinces (id),
    CONSTRAINT fk_users_regency_province
        FOREIGN KEY (regency_id, province_id)
        REFERENCES regions_regencies (id, province_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS feedback (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id INT DEFAULT NULL,
    message VARCHAR(2000) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_feedback_created_at (created_at),
    KEY idx_feedback_user (user_id),
    CONSTRAINT fk_feedback_user
        FOREIGN KEY (user_id) REFERENCES users (id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
