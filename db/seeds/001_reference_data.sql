-- Reference data required by the application.
-- Safe to run repeatedly.

INSERT INTO `Currencies`
(`ISO_code`, `created_datetime`, `last_modified_datetime`, `decimal_places`)
VALUES
    ('HKD', NOW(), NOW(), 2),
    ('RMB', NOW(), NOW(), 2),
    ('USD', NOW(), NOW(), 2)
ON DUPLICATE KEY UPDATE
                     `decimal_places` = VALUES(`decimal_places`),
                     `last_modified_datetime` = VALUES(`last_modified_datetime`);

INSERT INTO `Picklist_Values`
(`label`, `value`, `created_datetime`, `last_modified_datetime`,
 `order`, `type`, `master_type`, `master_value`)
VALUES
    ('Buy', 'buy', NOW(), NOW(), 1, 'transaction_type', NULL, NULL),
    ('Cash Dividend', 'cash_dividend', NOW(), NOW(), 3, 'transaction_type', NULL, NULL),
    ('Depositary Receipts', 'depository_receipts', NOW(), NOW(), 1, 'stock_subcategory', 'stock_category', 'equity'),
    ('Equity', 'equity', NOW(), NOW(), 1, 'stock_category', NULL, NULL),
    ('Equity Securities (GEM)', 'equity_securities_gem', NOW(), NOW(), 2, 'stock_subcategory', 'stock_category', 'equity'),
    ('Equity Securities (Main Board)', 'equity_securities_main', NOW(), NOW(), 3, 'stock_subcategory', 'stock_category', 'equity'),
    ('Exchange Traded Funds', 'etf', NOW(), NOW(), 6, 'stock_subcategory', 'stock_category', 'exchange_traded_products'),
    ('Exchange Traded Products', 'exchange_traded_products', NOW(), NOW(), 2, 'stock_category', NULL, NULL),
    ('Investment Companies', 'investment_companies', NOW(), NOW(), 4, 'stock_subcategory', 'stock_category', 'equity'),
    ('Leveraged and Inverse', 'leveraged_and_inverse', NOW(), NOW(), 7, 'stock_subcategory', 'stock_category', 'exchange_traded_products'),
    ('Other Unit Trusts/Mutual Funds', 'others', NOW(), NOW(), 8, 'stock_subcategory', 'stock_category', 'exchange_traded_products'),
    ('Real Estate Investment Trusts', 'reit', NOW(), NOW(), 3, 'stock_category', NULL, NULL),
    ('Scrip Dividend', 'scrip_dividend', NOW(), NOW(), 4, 'transaction_type', NULL, NULL),
    ('Sell', 'sell', NOW(), NOW(), 2, 'transaction_type', NULL, NULL),
    ('Trading Only Securities', 'trading_only_securities', NOW(), NOW(), 5, 'stock_subcategory', 'stock_category', 'equity')
ON DUPLICATE KEY UPDATE
                     `label` = VALUES(`label`),
                     `order` = VALUES(`order`),
                     `type` = VALUES(`type`),
                     `master_type` = VALUES(`master_type`),
                     `master_value` = VALUES(`master_value`),
                     `last_modified_datetime` = VALUES(`last_modified_datetime`);