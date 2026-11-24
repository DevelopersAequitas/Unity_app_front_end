# Peers Unity — Authentication, Registration & Onboarding Database Migration Guide

## 1. Executive Summary

This document specifies the exact database schema modifications required on the PHP/MySQL backend to support the upgraded Peers Unity Authentication, Registration, and Onboarding experience.

These changes:
- Support Google and Facebook social identities while preserving existing LinkedIn identities.
- Enable verification metadata tracking for WhatsApp/SMS OTP.
- Store onboarding company, sector, and business category data.
- Guarantee the single-display invariant for the first-registration paywall (`has_seen_first_registration_paywall`).
- Preserve backward compatibility for all existing active users and past sessions.

---

## 2. Table Modifications: `users` Table

### 2.1 Schema Alterations SQL

```sql
-- Migration: Add social login, verification, and first-registration paywall fields to users table
ALTER TABLE `users`
  -- Social provider IDs
  ADD COLUMN `google_id` VARCHAR(255) NULL DEFAULT NULL AFTER `email`,
  ADD COLUMN `facebook_id` VARCHAR(255) NULL DEFAULT NULL AFTER `google_id`,
  ADD COLUMN `linkedin_id` VARCHAR(255) NULL DEFAULT NULL AFTER `facebook_id`,
  ADD COLUMN `oauth_provider` ENUM('manual', 'google', 'facebook', 'linkedin') NOT NULL DEFAULT 'manual' AFTER `linkedin_id`,
  ADD COLUMN `social_avatar_url` VARCHAR(1024) NULL DEFAULT NULL AFTER `oauth_provider`,

  -- Phone verification metadata
  ADD COLUMN `is_phone_verified` TINYINT(1) NOT NULL DEFAULT 0 AFTER `phone`,
  ADD COLUMN `phone_verified_at` TIMESTAMP NULL DEFAULT NULL AFTER `is_phone_verified`,

  -- Date of birth (18+ verification)
  ADD COLUMN `dob` DATE NULL DEFAULT NULL AFTER `phone_verified_at`,

  -- Company & Onboarding metadata
  ADD COLUMN `company_name` VARCHAR(255) NULL DEFAULT NULL AFTER `dob`,
  ADD COLUMN `designation` VARCHAR(150) NULL DEFAULT NULL AFTER `company_name`,
  ADD COLUMN `sector_id` BIGINT UNSIGNED NULL DEFAULT NULL AFTER `designation`,
  ADD COLUMN `business_category_id` BIGINT UNSIGNED NULL DEFAULT NULL AFTER `sector_id`,
  ADD COLUMN `onboarding_completed` TINYINT(1) NOT NULL DEFAULT 0 AFTER `business_category_id`,

  -- First-registration paywall tracking
  ADD COLUMN `has_seen_first_registration_paywall` TINYINT(1) NOT NULL DEFAULT 0 AFTER `onboarding_completed`,
  ADD COLUMN `first_registration_paywall_shown_at` TIMESTAMP NULL DEFAULT NULL AFTER `has_seen_first_registration_paywall`;

-- Indexes for performance and uniqueness
ALTER TABLE `users`
  ADD INDEX `idx_users_google_id` (`google_id`),
  ADD INDEX `idx_users_facebook_id` (`facebook_id`),
  ADD INDEX `idx_users_linkedin_id` (`linkedin_id`),
  ADD INDEX `idx_users_oauth_provider` (`oauth_provider`),
  ADD INDEX `idx_users_sector_id` (`sector_id`),
  ADD INDEX `idx_users_business_category_id` (`business_category_id`),
  ADD INDEX `idx_users_paywall_seen` (`has_seen_first_registration_paywall`);
```

### 2.2 Foreign Key Constraints (Optional / Recommended)

If foreign keys are enforced in the schema:
```sql
ALTER TABLE `users`
  ADD CONSTRAINT `fk_users_sector`
    FOREIGN KEY (`sector_id`) REFERENCES `business_categories` (`id`)
    ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_users_category`
    FOREIGN KEY (`business_category_id`) REFERENCES `business_categories` (`id`)
    ON DELETE SET NULL ON UPDATE CASCADE;
```

---

## 3. Dedicated Social Accounts Table (Optional Multi-Provider Mapping)

For enterprise setups where a single user may link multiple providers (e.g., both Google and LinkedIn to the same account):

```sql
CREATE TABLE IF NOT EXISTS `user_social_accounts` (
  `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `provider` ENUM('google', 'facebook', 'linkedin') NOT NULL,
  `provider_user_id` VARCHAR(255) NOT NULL,
  `provider_email` VARCHAR(255) NULL DEFAULT NULL,
  `avatar_url` VARCHAR(1024) NULL DEFAULT NULL,
  `raw_token_data` TEXT NULL DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `uniq_provider_user` (`provider`, `provider_user_id`),
  INDEX `idx_social_user_id` (`user_id`),
  CONSTRAINT `fk_social_accounts_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

---

## 4. Phone Verification Tokens Table

To securely store WhatsApp/SMS OTP state during the multi-step registration flow:

```sql
CREATE TABLE IF NOT EXISTS `phone_verifications` (
  `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `phone` VARCHAR(30) NOT NULL,
  `otp_code_hash` VARCHAR(255) NOT NULL,
  `verification_token` VARCHAR(128) NOT NULL,
  `status` ENUM('pending', 'verified', 'consumed', 'expired') NOT NULL DEFAULT 'pending',
  `attempts` INT UNSIGNED NOT NULL DEFAULT 0,
  `expires_at` TIMESTAMP NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `verified_at` TIMESTAMP NULL DEFAULT NULL,
  INDEX `idx_phone_verification_token` (`verification_token`),
  INDEX `idx_phone_status` (`phone`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

---

## 5. Existing Users Data Migration (Preserving Invariant)

To ensure that existing returning users **never** see the first-registration paywall or are prompted for onboarding:

```sql
-- Existing active users must have paywall flag set to 1 so they are never interrupted
UPDATE `users`
SET
  `has_seen_first_registration_paywall` = 1,
  `onboarding_completed` = 1
WHERE `created_at` < NOW();
```

---

## 6. Rollback Script

If a rollback is required, execute the following script:

```sql
-- ROLLBACK SCRIPT: Revert all additions
ALTER TABLE `users`
  DROP FOREIGN KEY `fk_users_sector`,
  DROP FOREIGN KEY `fk_users_category`,
  DROP INDEX `idx_users_google_id`,
  DROP INDEX `idx_users_facebook_id`,
  DROP INDEX `idx_users_linkedin_id`,
  DROP INDEX `idx_users_oauth_provider`,
  DROP INDEX `idx_users_sector_id`,
  DROP INDEX `idx_users_business_category_id`,
  DROP INDEX `idx_users_paywall_seen`,
  DROP COLUMN `google_id`,
  DROP COLUMN `facebook_id`,
  DROP COLUMN `linkedin_id`,
  DROP COLUMN `oauth_provider`,
  DROP COLUMN `social_avatar_url`,
  DROP COLUMN `is_phone_verified`,
  DROP COLUMN `phone_verified_at`,
  DROP COLUMN `dob`,
  DROP COLUMN `company_name`,
  DROP COLUMN `designation`,
  DROP COLUMN `sector_id`,
  DROP COLUMN `business_category_id`,
  DROP COLUMN `onboarding_completed`,
  DROP COLUMN `has_seen_first_registration_paywall`,
  DROP COLUMN `first_registration_paywall_shown_at`;

DROP TABLE IF EXISTS `user_social_accounts`;
DROP TABLE IF EXISTS `phone_verifications`;
```
