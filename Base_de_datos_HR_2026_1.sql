DROP DATABASE IF EXISTS `hr`;
CREATE DATABASE `hr` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `hr`;
-- Adaptado para Examen Final 1TEL05 (2026-1) - Microservicios HR
-- Compatible con MySQL 8.0+ y las entidades Employee / Job de EF_2026_1_Service_Listar

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `jobs`
--

DROP TABLE IF EXISTS `employees`;
DROP TABLE IF EXISTS `jobs`;

CREATE TABLE `jobs` (
  `job_id` varchar(20) NOT NULL,
  `job_title` varchar(50) NOT NULL,
  `min_salary` varchar(25) NOT NULL,
  `max_salary` varchar(25) NOT NULL,
  PRIMARY KEY (`job_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `jobs`
--

LOCK TABLES `jobs` WRITE;
INSERT INTO `jobs` (`job_id`, `job_title`, `min_salary`, `max_salary`) VALUES
('AC_ACCOUNT', 'Public Accountant', '4200', '9000'),
('AC_MGR', 'Accounting Manager', '8200', '16000'),
('AD_ASST', 'Administration Assistant', '3000', '6000'),
('AD_PRES', 'President', '20000', '40000'),
('AD_VP', 'Administration Vice President', '15000', '30000'),
('FI_ACCOUNT', 'Accountant', '4200', '9000'),
('FI_MGR', 'Finance Manager', '8200', '16000'),
('HR_REP', 'Human Resources Representative', '4000', '9000'),
('IT_PROG', 'Programmer', '4000', '10000'),
('MK_MAN', 'Marketing Manager', '9000', '15000'),
('MK_REP', 'Marketing Representative', '4000', '9000'),
('PR_REP', 'Public Relations Representative', '4500', '10500'),
('PU_CLERK', 'Purchasing Clerk', '2500', '5500'),
('PU_MAN', 'Purchasing Manager', '8000', '15000'),
('SA_MAN', 'Sales Manager', '10000', '20000'),
('SA_REP', 'Sales Representative', '6000', '12000'),
('SH_CLERK', 'Shipping Clerk', '2500', '5500'),
('ST_CLERK', 'Stock Clerk', '2000', '5000'),
('ST_MAN', 'Stock Manager', '5500', '8500');
UNLOCK TABLES;

--
-- Table structure for table `employees`
--

CREATE TABLE `employees` (
  `employee_id` int NOT NULL,
  `first_name` varchar(20) DEFAULT NULL,
  `last_name` varchar(25) NOT NULL,
  `job_id` varchar(20) DEFAULT NULL,
  `email` varchar(25) NOT NULL,
  `phone_number` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`employee_id`),
  KEY `fk_employees_jobs` (`job_id`),
  CONSTRAINT `fk_employees_jobs` FOREIGN KEY (`job_id`) REFERENCES `jobs` (`job_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `employees`
-- (Nota: el id 210 se deja libre para probar POST /api/employee con Jean Picard)
--

LOCK TABLES `employees` WRITE;
INSERT INTO `employees` (`employee_id`, `first_name`, `last_name`, `job_id`, `email`, `phone_number`) VALUES
(100, 'Steven', 'King', 'AD_PRES', 'sking@company.com', '515.123.4560'),
(101, 'Neena', 'Kochhar', 'AD_VP', 'nkochhar@company.com', '515.123.4568'),
(102, 'Lex', 'De Haan', 'AD_VP', 'LDEHAAN', '515.123.4569'),
(103, 'Alexander', 'Hunold', 'IT_PROG', 'AHUNOLD', '590.423.4567'),
(104, 'Bruce', 'Ernst', 'IT_PROG', 'BERNST', '590.423.4568'),
(105, 'David', 'Austin', 'IT_PROG', 'DAUSTIN', '590.423.4569'),
(106, 'Valli', 'Pataballa', 'IT_PROG', 'VPATABAL', '590.423.4560'),
(107, 'Diana', 'Lorentz', 'IT_PROG', 'DLORENTZ', '590.423.5567'),
(108, 'Nancy', 'Greenberg', 'FI_MGR', 'NGREENBE', '515.124.4569'),
(109, 'Daniel', 'Faviet', 'FI_ACCOUNT', 'DFAVIET', '515.124.4169'),
(110, 'John', 'Chen', 'FI_ACCOUNT', 'JCHEN', '515.124.4269'),
(111, 'Ismael', 'Sciarra', 'FI_ACCOUNT', 'ISCIARRA', '515.124.4369'),
(112, 'Jose Manuel', 'Urman', 'FI_ACCOUNT', 'JMURMAN', '515.124.4469'),
(113, 'Luis', 'Popp', 'FI_ACCOUNT', 'LPOPP', '515.124.4567'),
(114, 'Den', 'Raphaely', 'PU_MAN', 'DRAPHEAL', '515.127.4561'),
(120, 'Matthew', 'Weiss', 'ST_MAN', 'MWEISS', '650.123.1234'),
(145, 'John', 'Russell', 'SA_MAN', 'JRUSSEL', '011.44.1344.429268'),
(193, 'Britney', 'Everett', 'SH_CLERK', 'BEVERETT', '650.501.2876'),
(200, 'Jennifer', 'Whalen', 'AD_ASST', 'JWHALEN', '515.123.4444'),
(201, 'Michael', 'Hartstein', 'MK_MAN', 'MHARTSTE', '515.123.5555'),
(202, 'Pat', 'Fay', 'MK_REP', 'PFAY', '603.123.6666'),
(203, 'Susan', 'Mavris', 'HR_REP', 'SMAVRIS', '515.123.7777'),
(204, 'Hermann', 'Baer', 'PR_REP', 'HBAER', '515.123.8888'),
(205, 'Shelley', 'Higgins', 'AC_MGR', 'SHIGGINS', '515.123.8080'),
(206, 'William', 'Gietz', 'AC_ACCOUNT', 'WGIETZ', '515.123.8181');
UNLOCK TABLES;

/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
