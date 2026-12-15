-- SomwhangShop database schema (structure only, no data)
-- ไฟล์นี้มีเฉพาะโครงสร้างตาราง ไม่มีข้อมูลลูกค้า ออเดอร์ หรือ token ใด ๆ
-- Target: MySQL 8.0, charset utf8mb3/utf8mb4

-- --------------------------------------


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb3 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


-- 
-- Definition of __efmigrationshistory
-- 

DROP TABLE IF EXISTS `__efmigrationshistory`;
CREATE TABLE IF NOT EXISTS `__efmigrationshistory` (
  `MigrationId` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ProductVersion` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`MigrationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 
-- Dumping data for table __efmigrationshistory
-- 

/*!40000 ALTER TABLE `__efmigrationshistory` DISABLE KEYS */;
/*!40000 ALTER TABLE `__efmigrationshistory` ENABLE KEYS */;

-- 
-- Definition of affiliatevisits
-- 

DROP TABLE IF EXISTS `affiliatevisits`;
CREATE TABLE IF NOT EXISTS `affiliatevisits` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `AffiliateId` varchar(50) NOT NULL,
  `VisitDate` date NOT NULL,
  `VisitCount` int DEFAULT '0',
  PRIMARY KEY (`Id`),
  UNIQUE KEY `AffiliateId` (`AffiliateId`,`VisitDate`)
) ENGINE=InnoDB AUTO_INCREMENT=938 DEFAULT CHARSET=utf8mb3;

-- 
-- Dumping data for table affiliatevisits
-- 

/*!40000 ALTER TABLE `affiliatevisits` DISABLE KEYS */;
/*!40000 ALTER TABLE `affiliatevisits` ENABLE KEYS */;

-- 
-- Definition of appsettings
-- 

DROP TABLE IF EXISTS `appsettings`;
CREATE TABLE IF NOT EXISTS `appsettings` (
  `SettingKey` varchar(255) NOT NULL,
  `SettingValue` longtext,
  PRIMARY KEY (`SettingKey`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- 
-- Dumping data for table appsettings
-- 

/*!40000 ALTER TABLE `appsettings` DISABLE KEYS */;
/*!40000 ALTER TABLE `appsettings` ENABLE KEYS */;

-- 
-- Definition of customers
-- 

DROP TABLE IF EXISTS `customers`;
CREATE TABLE IF NOT EXISTS `customers` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `Name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `PhoneNumber` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `LineId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `FacebookId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 
-- Dumping data for table customers
-- 

/*!40000 ALTER TABLE `customers` DISABLE KEYS */;
/*!40000 ALTER TABLE `customers` ENABLE KEYS */;

-- 
-- Definition of facebook_page_configs
-- 

DROP TABLE IF EXISTS `facebook_page_configs`;
CREATE TABLE IF NOT EXISTS `facebook_page_configs` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `AdminNote` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PageId` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PageAccessToken` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `LastUpdated` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 
-- Dumping data for table facebook_page_configs
-- 

/*!40000 ALTER TABLE `facebook_page_configs` DISABLE KEYS */;
/*!40000 ALTER TABLE `facebook_page_configs` ENABLE KEYS */;

-- 
-- Definition of auto_reply_items
-- 

DROP TABLE IF EXISTS `auto_reply_items`;
CREATE TABLE IF NOT EXISTS `auto_reply_items` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `FacebookPageConfigId` int NOT NULL,
  `Keywords` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ReplyMessage` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ReplyType` varchar(50) DEFAULT 'text',
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`Id`),
  KEY `IX_auto_reply_items_FacebookPageConfigId` (`FacebookPageConfigId`),
  CONSTRAINT `FK_auto_reply_items_facebook_page_configs_FacebookPageConfigId` FOREIGN KEY (`FacebookPageConfigId`) REFERENCES `facebook_page_configs` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 
-- Dumping data for table auto_reply_items
-- 

/*!40000 ALTER TABLE `auto_reply_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `auto_reply_items` ENABLE KEYS */;

-- 
-- Definition of linebotconfigs
-- 

DROP TABLE IF EXISTS `linebotconfigs`;
CREATE TABLE IF NOT EXISTS `linebotconfigs` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `AdminNote` longtext,
  `ChannelAccessToken` longtext,
  `ChannelSecret` longtext,
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  `LastUpdated` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 
-- Dumping data for table linebotconfigs
-- 

/*!40000 ALTER TABLE `linebotconfigs` DISABLE KEYS */;
/*!40000 ALTER TABLE `linebotconfigs` ENABLE KEYS */;

-- 
-- Definition of lineautoreplyitems
-- 

DROP TABLE IF EXISTS `lineautoreplyitems`;
CREATE TABLE IF NOT EXISTS `lineautoreplyitems` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `LineBotConfigId` int NOT NULL,
  `Keywords` longtext,
  `ReplyMessage` longtext,
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`Id`),
  KEY `FK_LineAutoReplyItems_LineBotConfigs_LineBotConfigId` (`LineBotConfigId`),
  CONSTRAINT `FK_LineAutoReplyItems_LineBotConfigs_LineBotConfigId` FOREIGN KEY (`LineBotConfigId`) REFERENCES `linebotconfigs` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 
-- Dumping data for table lineautoreplyitems
-- 

/*!40000 ALTER TABLE `lineautoreplyitems` DISABLE KEYS */;
/*!40000 ALTER TABLE `lineautoreplyitems` ENABLE KEYS */;

-- 
-- Definition of orderitems
-- 

DROP TABLE IF EXISTS `orderitems`;
CREATE TABLE IF NOT EXISTS `orderitems` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OrderId` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ProductName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Price` decimal(65,2) NOT NULL,
  `Quantity` int NOT NULL,
  `TotalPrice` decimal(65,2) NOT NULL,
  `ProductId` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=105 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 
-- Dumping data for table orderitems
-- 

/*!40000 ALTER TABLE `orderitems` DISABLE KEYS */;
/*!40000 ALTER TABLE `orderitems` ENABLE KEYS */;

-- 
-- Definition of orders
-- 

DROP TABLE IF EXISTS `orders`;
CREATE TABLE IF NOT EXISTS `orders` (
  `OrderId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OrderDate` datetime(2) NOT NULL,
  `TotalAmount` decimal(65,2) NOT NULL,
  `CustomerName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ShippingAddress` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PhoneNumber` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SlipImageUrl` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `Email` longtext,
  `TransRef` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AffiliateId` varchar(255) DEFAULT NULL,
  `TrackingNumber` longtext CHARACTER SET big5 COLLATE big5_chinese_ci,
  `ShippingCost` decimal(10,2) NOT NULL DEFAULT '0.00',
  `CourierName` varchar(50) DEFAULT NULL,
  `Channel` varchar(20) DEFAULT 'Web',
  `ActualShippingCost` decimal(10,2) DEFAULT '0.00',
  PRIMARY KEY (`OrderId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 
-- Dumping data for table orders
-- 

/*!40000 ALTER TABLE `orders` DISABLE KEYS */;

/*!40000 ALTER TABLE `orders` ENABLE KEYS */;

-- 
-- Definition of productviews
-- 

DROP TABLE IF EXISTS `productviews`;
CREATE TABLE IF NOT EXISTS `productviews` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `ProductId` int NOT NULL,
  `ViewCount` int DEFAULT '0',
  PRIMARY KEY (`Id`),
  UNIQUE KEY `ProductId` (`ProductId`)
) ENGINE=InnoDB AUTO_INCREMENT=8411 DEFAULT CHARSET=utf8mb3;

-- 
-- Dumping data for table productviews
-- 

/*!40000 ALTER TABLE `productviews` DISABLE KEYS */;
/*!40000 ALTER TABLE `productviews` ENABLE KEYS */;

-- 
-- Definition of shippingconfigs
-- 

DROP TABLE IF EXISTS `shippingconfigs`;
CREATE TABLE IF NOT EXISTS `shippingconfigs` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `ShopId` int NOT NULL,
  `CourierName` varchar(50) NOT NULL,
  `BaseRate` decimal(10,2) NOT NULL DEFAULT '40.00',
  `FreeShippingThreshold` decimal(10,2) NOT NULL DEFAULT '500.00',
  `IsActive` tinyint(1) DEFAULT '1',
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb3;

-- 
-- Dumping data for table shippingconfigs
-- 

/*!40000 ALTER TABLE `shippingconfigs` DISABLE KEYS */;
/*!40000 ALTER TABLE `shippingconfigs` ENABLE KEYS */;

-- 
-- Definition of shippingtiers
-- 

DROP TABLE IF EXISTS `shippingtiers`;
CREATE TABLE IF NOT EXISTS `shippingtiers` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `ShopId` int NOT NULL,
  `CourierName` varchar(50) NOT NULL,
  `MinWeight` decimal(10,2) NOT NULL,
  `MaxWeight` decimal(10,2) NOT NULL,
  `Price` decimal(10,2) NOT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=163 DEFAULT CHARSET=utf8mb3;

-- 
-- Dumping data for table shippingtiers
-- 

/*!40000 ALTER TABLE `shippingtiers` DISABLE KEYS */;
/*!40000 ALTER TABLE `shippingtiers` ENABLE KEYS */;

-- 
-- Definition of shops
-- 

DROP TABLE IF EXISTS `shops`;
CREATE TABLE IF NOT EXISTS `shops` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `Name` varchar(255) NOT NULL,
  `Description` text,
  `ImageUrl` text,
  `LinkUrl` varchar(255) DEFAULT NULL,
  `IsActive` tinyint(1) DEFAULT '1',
  `DisplayOrder` int DEFAULT '0',
  `PromptPayId` varchar(50) DEFAULT NULL,
  `PromptPayName` varchar(255) DEFAULT NULL,
  `QrCodeUrl` longtext,
  `CalcType` varchar(20) DEFAULT 'Weight',
  `FreeThreshold` decimal(10,2) DEFAULT '3.00',
  `BaseShippingFee` decimal(10,2) DEFAULT '50.00',
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb3;

-- 
-- Dumping data for table shops
-- 

/*!40000 ALTER TABLE `shops` DISABLE KEYS */;
/*!40000 ALTER TABLE `shops` ENABLE KEYS */;

-- 
-- Definition of products
-- 

DROP TABLE IF EXISTS `products`;
CREATE TABLE IF NOT EXISTS `products` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `ShopId` int NOT NULL,
  `Name` varchar(255) NOT NULL,
  `Price` decimal(10,2) NOT NULL,
  `Description` text,
  `ImageUrl` longtext,
  `Category` varchar(100) DEFAULT NULL,
  `IsActive` tinyint(1) DEFAULT '1',
  `StockQuantity` int NOT NULL DEFAULT '100',
  `Weight` decimal(10,2) NOT NULL DEFAULT '1.00',
  `CostPrice` decimal(10,2) DEFAULT '0.00',
  PRIMARY KEY (`Id`),
  KEY `ShopId` (`ShopId`),
  CONSTRAINT `products_ibfk_1` FOREIGN KEY (`ShopId`) REFERENCES `shops` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb3;

-- 
-- Dumping data for table products
-- 

/*!40000 ALTER TABLE `products` DISABLE KEYS */;
/*!40000 ALTER TABLE `products` ENABLE KEYS */;

-- 
-- Definition of sitevisits
-- 

DROP TABLE IF EXISTS `sitevisits`;
CREATE TABLE IF NOT EXISTS `sitevisits` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `VisitDate` date NOT NULL,
  `VisitCount` int DEFAULT '0',
  PRIMARY KEY (`Id`),
  UNIQUE KEY `VisitDate` (`VisitDate`)
) ENGINE=InnoDB AUTO_INCREMENT=2635 DEFAULT CHARSET=utf8mb3;

-- 
-- Dumping data for table sitevisits
-- 

/*!40000 ALTER TABLE `sitevisits` DISABLE KEYS */;
/*!40000 ALTER TABLE `sitevisits` ENABLE KEYS */;

-- 
-- Definition of slip_audit_logs
-- 

DROP TABLE IF EXISTS `slip_audit_logs`;
CREATE TABLE IF NOT EXISTS `slip_audit_logs` (
  `LogId` int NOT NULL AUTO_INCREMENT,
  `ShopId` int NOT NULL DEFAULT '1',
  `AttemptDate` datetime DEFAULT CURRENT_TIMESTAMP COMMENT 'เวลาที่ทำรายการ',
  `CustomerName` varchar(255) DEFAULT NULL COMMENT 'ชื่อลูกค้าที่กรอกมา',
  `PhoneNumber` varchar(50) DEFAULT NULL COMMENT 'เบอร์โทรศัพท์',
  `Amount` decimal(10,2) DEFAULT NULL COMMENT 'ยอดเงินที่พยายามสั่งซื้อ',
  `Status` varchar(50) DEFAULT NULL COMMENT 'สถานะ เช่น Rejected, Duplicate',
  `Reason` text COMMENT 'สาเหตุที่ปฏิเสธ เช่น สลิปซ้ำ, ยอดไม่ตรง',
  `SlipImageUrl` text COMMENT 'ลิงก์รูปสลิปที่แนบมา',
  PRIMARY KEY (`LogId`)
) ENGINE=InnoDB AUTO_INCREMENT=85 DEFAULT CHARSET=utf8mb3;

-- 
-- Dumping data for table slip_audit_logs
-- 

/*!40000 ALTER TABLE `slip_audit_logs` DISABLE KEYS */;
/*!40000 ALTER TABLE `slip_audit_logs` ENABLE KEYS */;

-- 
-- Definition of slipconfigs
-- 

DROP TABLE IF EXISTS `slipconfigs`;
CREATE TABLE IF NOT EXISTS `slipconfigs` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `ShopId` int NOT NULL,
  `ApiUrl` longtext,
  `ApiToken` longtext,
  `ShopNameKey` longtext,
  `ShopPromptPay` longtext,
  `IsActive` tinyint(1) DEFAULT '1',
  `LastUpdated` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`Id`),
  KEY `idx_shop_id` (`ShopId`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb3;

-- 
-- Dumping data for table slipconfigs
-- 

/*!40000 ALTER TABLE `slipconfigs` DISABLE KEYS */;
/*!40000 ALTER TABLE `slipconfigs` ENABLE KEYS */;

-- 
-- Definition of sliptransactions
-- 

DROP TABLE IF EXISTS `sliptransactions`;
CREATE TABLE IF NOT EXISTS `sliptransactions` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `TransRef` varchar(100) NOT NULL,
  `BankName` varchar(50) DEFAULT NULL,
  `SenderName` varchar(255) DEFAULT NULL,
  `Amount` decimal(10,2) NOT NULL,
  `CreatedDate` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `TransRef` (`TransRef`)
) ENGINE=InnoDB AUTO_INCREMENT=48 DEFAULT CHARSET=utf8mb3;

-- 
-- Dumping data for table sliptransactions
-- 

/*!40000 ALTER TABLE `sliptransactions` DISABLE KEYS */;
/*!40000 ALTER TABLE `sliptransactions` ENABLE KEYS */;

-- 
-- Definition of stocktransactions
-- 

DROP TABLE IF EXISTS `stocktransactions`;
CREATE TABLE IF NOT EXISTS `stocktransactions` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `ProductId` int NOT NULL,
  `Quantity` int NOT NULL,
  `Type` varchar(50) NOT NULL,
  `Note` text,
  `CreatedAt` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`Id`),
  KEY `ProductId` (`ProductId`),
  CONSTRAINT `stocktransactions_ibfk_1` FOREIGN KEY (`ProductId`) REFERENCES `products` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=56 DEFAULT CHARSET=utf8mb3;

-- 
-- Dumping data for table stocktransactions
-- 

/*!40000 ALTER TABLE `stocktransactions` DISABLE KEYS */;
/*!40000 ALTER TABLE `stocktransactions` ENABLE KEYS */;

-- 
-- Definition of voice_qnas
-- 

DROP TABLE IF EXISTS `voice_qnas`;
CREATE TABLE IF NOT EXISTS `voice_qnas` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `Keywords` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Answer` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  `Category` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT 'General',
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 
-- Dumping data for table voice_qnas
-- 

/*!40000 ALTER TABLE `voice_qnas` DISABLE KEYS */;
/*!40000 ALTER TABLE `voice_qnas` ENABLE KEYS */;

-- 
-- Definition of voicelogs
-- 

DROP TABLE IF EXISTS `voicelogs`;
CREATE TABLE IF NOT EXISTS `voicelogs` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `CallId` varchar(100) NOT NULL,
  `CallerPhone` varchar(20) NOT NULL,
  `Transcript` text,
  `AudioUrl` varchar(255) DEFAULT NULL,
  `Intent` varchar(50) DEFAULT NULL,
  `Parameters` text,
  `CreatedAt` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=389 DEFAULT CHARSET=utf8mb3;

-- 
-- Dumping data for table voicelogs
-- 

/*!40000 ALTER TABLE `voicelogs` DISABLE KEYS */;
/*!40000 ALTER TABLE `voicelogs` ENABLE KEYS */;


/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;


-- Dump completed on 2569-03-07 12:01:27
-- Total time: 0:0:0:0:36 (d:h:m:s:ms)
