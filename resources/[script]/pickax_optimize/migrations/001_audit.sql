-- Journal d'audit des mouvements d'argent (voir exports.pickax_optimize:Audit)
CREATE TABLE IF NOT EXISTS `pickax_audit` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `license` VARCHAR(60) NOT NULL,
  `name` VARCHAR(80) NOT NULL,
  `source` VARCHAR(40) NOT NULL,
  `amount` INT NOT NULL,
  `account` VARCHAR(20) NOT NULL,
  `note` VARCHAR(200) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_audit_license` (`license`),
  KEY `idx_audit_at` (`at`)
);
