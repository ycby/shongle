-- migrate:up

--
-- Table structure for table `Currencies`
--

CREATE TABLE `Currencies` (
  `ISO_code` varchar(5) NOT NULL,
  `created_datetime` datetime NOT NULL,
  `last_modified_datetime` datetime NOT NULL,
  `decimal_places` tinyint(3) unsigned NOT NULL DEFAULT 2 COMMENT 'for storing the number of decimal places per currency',
  PRIMARY KEY (`ISO_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Table structure for table `Picklist_Values`
--

CREATE TABLE `Picklist_Values` (
    `label` varchar(100) NOT NULL,
    `value` varchar(100) NOT NULL,
    `created_datetime` datetime NOT NULL DEFAULT current_timestamp(),
    `last_modified_datetime` datetime NOT NULL DEFAULT current_timestamp(),
    `order` int(10) unsigned NOT NULL,
    `type` varchar(100) NOT NULL,
    `master_type` varchar(100) DEFAULT NULL,
    `master_value` varchar(100) DEFAULT NULL,
    PRIMARY KEY (`value`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Table structure for table `Tickers`
--

CREATE TABLE `Tickers` (
    `ticker_no` varchar(10) NOT NULL,
    `created_datetime` datetime NOT NULL DEFAULT current_timestamp(),
    `last_modified_datetime` datetime NOT NULL DEFAULT current_timestamp(),
     PRIMARY KEY (`ticker_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Ticker Numbers are aliases for companies listed on the stock market. While they should be unique while listed, other companies can take over an unused number if a company ever delists.';

--
-- Table structure for table `Stocks`
--

CREATE TABLE `Stocks` (
    `ticker_no` varchar(10) NOT NULL,
    `name` varchar(100) NOT NULL,
    `full_name` varchar(255) DEFAULT NULL,
    `description` text DEFAULT NULL,
    `created_datetime` datetime NOT NULL DEFAULT current_timestamp(),
    `last_modified_datetime` datetime NOT NULL DEFAULT current_timestamp(),
    `category` varchar(100) NOT NULL,
    `subcategory` varchar(100) DEFAULT NULL,
    `board_lot` int(10) unsigned DEFAULT NULL,
    `ISIN` varchar(100) DEFAULT NULL,
    `currency` varchar(5) NOT NULL,
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `is_active` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Tracks which "stock" is currently listed',
    `is_tracked` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'for determining if the stock is being tracked',
    `merged_id` int(11) DEFAULT NULL COMMENT 'For storing the id of the Stock that this record was merged into',
    PRIMARY KEY (`id`),
    KEY `Stock_Currency_FK` (`currency`),
    KEY `Stock_Picklist_Values_FK_Subcategory` (`subcategory`),
    KEY `Stock_Picklist_Values_FK_Category` (`category`),
    KEY `Stock_Ticker_FK` (`ticker_no`),
    CONSTRAINT `Stock_Currency_FK` FOREIGN KEY (`currency`) REFERENCES `Currencies` (`ISO_code`) ON UPDATE CASCADE,
    CONSTRAINT `Stock_Picklist_Values_FK_Category` FOREIGN KEY (`category`) REFERENCES `Picklist_Values` (`value`),
    CONSTRAINT `Stock_Picklist_Values_FK_Subcategory` FOREIGN KEY (`subcategory`) REFERENCES `Picklist_Values` (`value`),
    CONSTRAINT `Stock_Ticker_FK` FOREIGN KEY (`ticker_no`) REFERENCES `Tickers` (`ticker_no`)
) ENGINE=InnoDB AUTO_INCREMENT=0 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Stores the Stock related information';

--
-- Table structure for table `Diary_Entries`
--

CREATE TABLE `Diary_Entries` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `title` varchar(100) NOT NULL,
  `content` text DEFAULT NULL,
  `created_datetime` datetime NOT NULL DEFAULT current_timestamp(),
  `last_modified_datetime` datetime NOT NULL DEFAULT current_timestamp(),
  `stock_id` int(11) NOT NULL,
  `posted_date` date NOT NULL,
  PRIMARY KEY (`id`),
  KEY `Diary_Entries_Stocks_FK` (`stock_id`),
  CONSTRAINT `Diary_Entries_Stocks_FK` FOREIGN KEY (`stock_id`) REFERENCES `Stocks` (`id`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=0 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Table structure for table `Short_Reporting`
--

CREATE TABLE `Short_Reporting` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `stock_id` int(11) DEFAULT NULL,
  `reporting_date` date NOT NULL,
  `shorted_shares` bigint(20) unsigned NOT NULL DEFAULT 0,
  `shorted_amount` bigint(20) unsigned NOT NULL DEFAULT 0,
  `created_datetime` datetime NOT NULL DEFAULT current_timestamp(),
  `last_modified_datetime` datetime NOT NULL DEFAULT current_timestamp(),
  `ticker_no` varchar(10) NOT NULL COMMENT 'Must be populated so even if stock id cannot be matched, manual setting is possible',
  `currency` varchar(3) NOT NULL DEFAULT 'HKD' COMMENT 'for linking up to currencies table so know how many dp',
  PRIMARY KEY (`id`),
  KEY `Short_Reporting_Stock_FK` (`stock_id`)
) ENGINE=InnoDB AUTO_INCREMENT=0 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Stores the Short Reporting data from the SFC';

--
-- Table structure for table `Stock_Transactions`
--

CREATE TABLE `Stock_Transactions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `amount` bigint(20) DEFAULT NULL COMMENT 'Stores the base amount of the transaction before fees.',
  `type` varchar(100) NOT NULL,
  `quantity` int(10) unsigned DEFAULT NULL COMMENT 'Theoretically shouldn''t go past billions. If so, need to change to use varchar',
  `fee` int(11) NOT NULL DEFAULT 0,
  `created_datetime` datetime NOT NULL DEFAULT current_timestamp(),
  `last_modified_datetime` datetime NOT NULL DEFAULT current_timestamp(),
  `amount_per_share` decimal(10,2) GENERATED ALWAYS AS (`amount` / nullif(`quantity`,0)) VIRTUAL,
  `currency` varchar(5) NOT NULL,
  `stock_id` int(11) NOT NULL,
  `transaction_date` date NOT NULL,
  PRIMARY KEY (`id`),
  KEY `Stock_Transactions_Picklist_Values_FK` (`type`),
  KEY `Stock_Transactions_Currencies_FK` (`currency`),
  KEY `Stock_Transactions_Stocks_FK` (`stock_id`),
  CONSTRAINT `Stock_Transactions_Currencies_FK` FOREIGN KEY (`currency`) REFERENCES `Currencies` (`ISO_code`) ON UPDATE CASCADE,
  CONSTRAINT `Stock_Transactions_Picklist_Values_FK` FOREIGN KEY (`type`) REFERENCES `Picklist_Values` (`value`) ON UPDATE CASCADE,
  CONSTRAINT `Stock_Transactions_Stocks_FK` FOREIGN KEY (`stock_id`) REFERENCES `Stocks` (`id`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=0 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Final view structure for view `Short_Reporting_w_Stocks`
--

CREATE OR REPLACE SQL SECURITY INVOKER
VIEW `Short_Reporting_w_Stocks` AS select `sr`.`id` AS `id`,`s`.`ticker_no` AS `ticker_no`,`sr`.`shorted_amount` AS `shorted_amount`,`sr`.`shorted_shares` AS `shorted_shares`,`sr`.`reporting_date` AS `reporting_date`,`sr`.`created_datetime` AS `created_datetime`,`sr`.`last_modified_datetime` AS `last_modified_datetime` from (`Short_Reporting` `sr` left join `Stocks` `s` on(`sr`.`stock_id` = `s`.`id`)) where `s`.`is_active` = 1 ;

--
-- Final view structure for view `Short_Reporting_wo_Stock_Id`
--

CREATE OR REPLACE SQL SECURITY INVOKER
VIEW `Short_Reporting_wo_Stock_Id` AS select `sr`.`id` AS `id`,`sr`.`stock_id` AS `stock_id`,`sr`.`reporting_date` AS `reporting_date`,`sr`.`shorted_shares` AS `shorted_shares`,`sr`.`shorted_amount` AS `shorted_amount`,`sr`.`currency` AS `currency`,`c`.`decimal_places` AS `decimal_places`,`sr`.`created_datetime` AS `created_datetime`,`sr`.`last_modified_datetime` AS `last_modified_datetime`,`sr`.`ticker_no` AS `ticker_no` from (`Short_Reporting` `sr` left join `Currencies` `c` on(`sr`.`currency` = `c`.`ISO_code`)) where `sr`.`stock_id` is null order by `sr`.`ticker_no`;

--
-- Final view structure for view `Short_Reporting_wo_Stock_Id_Distinct`
--

CREATE OR REPLACE SQL SECURITY INVOKER
VIEW `Short_Reporting_wo_Stock_Id_Distinct` AS select distinct `srwsi`.`ticker_no` AS `ticker_no` from `Short_Reporting_wo_Stock_Id` `srwsi` order by `srwsi`.`ticker_no`;

--
-- Final view structure for view `Stocks_w_Same_ISIN`
--

CREATE OR REPLACE SQL SECURITY INVOKER
VIEW `Stocks_w_Same_ISIN` AS select `s`.`ISIN` AS `ISIN`,`s`.`currency` AS `currency` from `Stocks` `s` where `s`.`merged_id` is null and `s`.`ISIN` <> '' group by `s`.`ISIN`,`s`.`currency` having count(`s`.`id`) > 1 ;

-- migrate:down
DROP VIEW IF EXISTS `Stocks_w_Same_ISIN`;
DROP VIEW IF EXISTS `Short_Reporting_wo_Stock_Id_Distinct`;
DROP VIEW IF EXISTS `Short_Reporting_wo_Stock_Id`;
DROP VIEW IF EXISTS `Short_Reporting_w_Stocks`;

DROP TABLE IF EXISTS `Diary_Entries`;
DROP TABLE IF EXISTS `Stock_Transactions`;
DROP TABLE IF EXISTS `Short_Reporting`;
DROP TABLE IF EXISTS `Stocks`;
DROP TABLE IF EXISTS `Tickers`;
DROP TABLE IF EXISTS `Picklist_Values`;
DROP TABLE IF EXISTS `Currencies`;