-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Oct 31, 2025 at 03:25 PM
-- Server version: 10.4.28-MariaDB
-- PHP Version: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `Power`
--

-- --------------------------------------------------------

--
-- Table structure for table `about_hero`
--

CREATE TABLE `about_hero` (
  `id` int(11) NOT NULL,
  `hero_title` varchar(255) NOT NULL DEFAULT 'About Us',
  `hero_description` text NOT NULL DEFAULT 'We are proud to serve industry leaders and innovative companies across various sectors with our reliable power solutions.',
  `hero_background_image` varchar(500) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `about_hero`
--

INSERT INTO `about_hero` (`id`, `hero_title`, `hero_description`, `hero_background_image`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Powering the Future with Green Energy', 'For over three decades, Perpetual Power Services Private Limited has been a pioneer in green energy innovation. We have been delivering sustainable and reliable power solutions to clients across India and around the world.', 'assests/hero.jpg', 1, '2025-10-02 17:40:01', '2025-10-31 14:04:01');

-- --------------------------------------------------------

--
-- Table structure for table `about_story`
--

CREATE TABLE `about_story` (
  `id` int(11) NOT NULL,
  `story_title` varchar(255) NOT NULL DEFAULT 'Our Story',
  `story_description` text NOT NULL DEFAULT 'Founded in 1990, Perpetual Power Services Private Limited has been at the forefront of green energy innovation for over three decades. What started as a small company with a vision to provide reliable power solutions has grown into a trusted name in the industry, serving clients across India and globally.',
  `story_image` varchar(500) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `about_story`
--

INSERT INTO `about_story` (`id`, `story_title`, `story_description`, `story_image`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Three Decades of Innovation', 'Since our inception in 1990, Perpetual Power Services Private Limited has been committed to revolutionizing the power industry through innovative green energy solutions. What started as a small enterprise has grown into a trusted name in sustainable power technology.\r\n\r\nOur journey began with a simple vision: to provide reliable, eco-friendly power solutions that meet the growing demands of modern industries while protecting our environment for future generations.', 'uploads/story/story_1759637709.jpeg', 1, '2025-10-02 17:40:01', '2025-10-05 04:15:09');

-- --------------------------------------------------------

--
-- Stand-in structure for view `active_certifications`
-- (See below for the actual view)
--
CREATE TABLE `active_certifications` (
`id` int(11)
,`certificate_title` varchar(255)
,`certificate_description` text
,`certificate_image` varchar(500)
,`certificate_issuer` varchar(255)
,`issue_date` date
,`expiry_date` date
,`certificate_number` varchar(100)
,`display_order` int(11)
,`created_at` timestamp
,`updated_at` timestamp
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `active_clients`
-- (See below for the actual view)
--
CREATE TABLE `active_clients` (
`id` int(11)
,`client_name` varchar(255)
,`client_industry` varchar(100)
,`client_logo` varchar(500)
,`client_description` text
,`client_website` varchar(255)
,`is_featured` tinyint(1)
,`display_order` int(11)
,`created_at` timestamp
,`updated_at` timestamp
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `active_products`
-- (See below for the actual view)
--
CREATE TABLE `active_products` (
`id` int(11)
,`product_title` varchar(255)
,`product_category` varchar(100)
,`category_display_name` varchar(100)
,`product_description` text
,`product_features` text
,`product_image_1` varchar(500)
,`product_image_2` varchar(500)
,`specification_image_1` varchar(500)
,`specification_image_2` varchar(500)
,`display_order` int(11)
,`created_at` timestamp
,`updated_at` timestamp
);

-- --------------------------------------------------------

--
-- Table structure for table `admin_users`
--

CREATE TABLE `admin_users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `full_name` varchar(255) NOT NULL,
  `role` enum('super_admin','admin','editor') DEFAULT 'admin',
  `is_active` tinyint(1) DEFAULT 1,
  `last_login` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `admin_users`
--

INSERT INTO `admin_users` (`id`, `username`, `email`, `password_hash`, `full_name`, `role`, `is_active`, `last_login`, `created_at`, `updated_at`) VALUES
(1, 'admin', 'admin@perpetualpower.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Admin User', 'super_admin', 1, NULL, '2025-10-02 17:40:01', '2025-10-02 17:40:01');

-- --------------------------------------------------------

--
-- Table structure for table `certifications`
--

CREATE TABLE `certifications` (
  `id` int(11) NOT NULL,
  `certificate_title` varchar(255) NOT NULL,
  `certificate_description` text DEFAULT NULL,
  `certificate_image` varchar(500) NOT NULL,
  `certificate_issuer` varchar(255) DEFAULT NULL,
  `issue_date` date DEFAULT NULL,
  `expiry_date` date DEFAULT NULL,
  `certificate_number` varchar(100) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `display_order` int(11) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `certifications`
--

INSERT INTO `certifications` (`id`, `certificate_title`, `certificate_description`, `certificate_image`, `certificate_issuer`, `issue_date`, `expiry_date`, `certificate_number`, `is_active`, `display_order`, `created_at`, `updated_at`) VALUES
(7, 'ISO 27001', 'ISO', 'uploads/certificates/cert_1759922046_68e6477e82d44.png', NULL, NULL, NULL, NULL, 1, 0, '2025-10-08 11:14:06', '2025-10-08 11:14:06'),
(8, 'ISO 14001:2015', 'ISO', 'uploads/certificates/cert_1759922421_68e648f54ab6f.png', NULL, NULL, NULL, NULL, 1, 0, '2025-10-08 11:20:21', '2025-10-08 11:20:21'),
(12, 'ROHS', 'ROHS', 'uploads/certificates/cert_1761064038_68f7b466ea9f2.png', NULL, NULL, NULL, NULL, 1, 0, '2025-10-21 16:27:18', '2025-10-21 16:27:18'),
(13, 'O6 CE Marking', 'O6 CE Marking', 'uploads/certificates/cert_1761064096_68f7b4a04decc.png', NULL, NULL, NULL, NULL, 1, 0, '2025-10-21 16:28:16', '2025-10-21 16:28:16'),
(14, 'ISO 9001-2015', 'ISO 9001-2015', 'uploads/certificates/cert_1761370256_68fc60909b745.png', NULL, NULL, NULL, NULL, 1, 0, '2025-10-25 05:30:56', '2025-10-25 05:30:56'),
(15, 'ISO 45001:2018', 'ISO 45001:2018', 'uploads/certificates/cert_1761370376_68fc61083ec83.png', NULL, NULL, NULL, NULL, 1, 0, '2025-10-25 05:32:56', '2025-10-25 05:32:56');

-- --------------------------------------------------------

--
-- Table structure for table `certifications_content`
--

CREATE TABLE `certifications_content` (
  `id` int(11) NOT NULL,
  `section_title` varchar(255) NOT NULL DEFAULT 'Our Certifications',
  `section_description` text NOT NULL DEFAULT 'Quality assurance and safety standards that guarantee the highest quality power solutions and equipment.',
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `certifications_content`
--

INSERT INTO `certifications_content` (`id`, `section_title`, `section_description`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Our Certifications', 'Quality assurance and safety standards that guarantee the highest quality power solutions and equipment.', 1, '2025-10-02 17:40:01', '2025-10-05 04:28:35'),
(2, 'Our Certifications & Quality Standards', 'We maintain the highest quality standards through rigorous testing, international certifications, and continuous improvement processes that ensure reliable and safe power solutions.', 1, '2025-10-05 04:30:22', '2025-10-05 04:30:22');

-- --------------------------------------------------------

--
-- Table structure for table `clients`
--

CREATE TABLE `clients` (
  `id` int(11) NOT NULL,
  `client_name` varchar(255) NOT NULL,
  `client_industry` varchar(100) NOT NULL,
  `client_logo` varchar(500) NOT NULL,
  `client_description` text DEFAULT NULL,
  `client_website` varchar(255) DEFAULT NULL,
  `is_featured` tinyint(1) DEFAULT 0,
  `is_active` tinyint(1) DEFAULT 1,
  `display_order` int(11) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `clients`
--

INSERT INTO `clients` (`id`, `client_name`, `client_industry`, `client_logo`, `client_description`, `client_website`, `is_featured`, `is_active`, `display_order`, `created_at`, `updated_at`) VALUES
(6, 'Hindustan Aeronautics Limited', 'Aeronautics', 'uploads/clients/client_1759921621_68e645d57064b.png', '', '', 0, 1, 0, '2025-10-08 11:07:01', '2025-10-08 11:07:01'),
(7, 'DRDO', 'Defence', 'uploads/clients/client_1759921655_68e645f70fe72.png', '', '', 0, 1, 0, '2025-10-08 11:07:35', '2025-10-08 11:07:35'),
(8, 'Coal India', 'Coal Industry', 'uploads/clients/client_1759921705_68e646293f3f9.png', '', '', 0, 1, 0, '2025-10-08 11:08:25', '2025-10-08 11:08:25'),
(9, 'University Of kerala', 'Education', 'uploads/clients/client_1759921763_68e646633bb4b.png', '', '', 0, 1, 0, '2025-10-08 11:09:23', '2025-10-08 11:09:23'),
(10, 'BSNL', 'Telecom', 'uploads/clients/client_1759921800_68e6468883321.png', '', '', 0, 1, 0, '2025-10-08 11:10:00', '2025-10-08 11:10:00'),
(11, 'NIAB', 'Education', 'uploads/clients/client_1760341057_68ecac413e2b6.png', '', '', 0, 1, 0, '2025-10-13 07:37:37', '2025-10-13 07:37:37'),
(12, 'Airports Authority of India', 'Airports', 'uploads/clients/client_1760341114_68ecac7a3cef5.png', '', '', 0, 1, 0, '2025-10-13 07:38:34', '2025-10-13 07:38:34'),
(13, 'Southern Naval Command', 'Defence', 'uploads/clients/client_1760341194_68ecaccaae334.png', '', '', 0, 1, 0, '2025-10-13 07:39:54', '2025-10-13 07:39:54'),
(14, 'SCCL', 'SCCL', 'uploads/clients/client_1760342028_68ecb00cd0537.png', '', '', 0, 1, 0, '2025-10-13 07:53:48', '2025-10-13 07:53:48'),
(15, 'ANGRAU', 'Education', 'uploads/clients/client_1760344738_68ecbaa25e168.png', '', '', 0, 1, 0, '2025-10-13 08:38:58', '2025-10-13 08:38:58'),
(24, 'Govermant Engineering Collage', 'Education', 'uploads/clients/client_1760444887_68ee41d73602d.png', '', '', 0, 1, 0, '2025-10-14 12:28:07', '2025-10-14 12:28:07'),
(31, 'Indian Army', 'Indian Army', 'uploads/clients/client_1760460962_68ee80a2aec05.png', '', '', 0, 1, 0, '2025-10-14 16:56:02', '2025-10-14 16:56:02'),
(38, 'TECOSIM', 'TECOSIM', 'uploads/clients/client_1760461132_68ee814c508cc.png', '', '', 0, 1, 0, '2025-10-14 16:58:52', '2025-10-14 16:58:52'),
(39, 'ISRO', 'ISRO', 'uploads/clients/client_1760461148_68ee815c7c625.png', '', '', 0, 1, 0, '2025-10-14 16:59:08', '2025-10-14 16:59:08'),
(56, 'KSBCDC', 'Goverment', 'uploads/clients/client_1761028752_68f72a9059f44.png', '', '', 0, 1, 0, '2025-10-21 06:39:12', '2025-10-21 06:39:12'),
(57, 'KMSCL', 'KMSCL', 'uploads/clients/client_1761028930_68f72b4220704.png', '', '', 0, 1, 0, '2025-10-21 06:42:10', '2025-10-21 06:42:10'),
(58, 'Nandani Milk Farm', 'Dairy', 'uploads/clients/client_1761028976_68f72b7043965.png', '', '', 0, 1, 0, '2025-10-21 06:42:56', '2025-10-21 06:42:56'),
(59, 'KSNDMC', 'KSNDMC', 'uploads/clients/client_1761029032_68f72ba89106a.png', '', '', 0, 1, 0, '2025-10-21 06:43:52', '2025-10-21 06:43:52'),
(60, 'MPT', 'MPT', 'uploads/clients/client_1761029068_68f72bcc98e85.png', '', '', 0, 1, 0, '2025-10-21 06:44:28', '2025-10-21 06:44:28'),
(61, 'NAVAL', 'ARMY', 'uploads/clients/client_1761029112_68f72bf82c65a.png', '', '', 0, 1, 0, '2025-10-21 06:45:12', '2025-10-21 06:45:12'),
(62, 'New Manglore Port Authority', 'PORT', 'uploads/clients/client_1761029236_68f72c74a9d41.png', '', '', 0, 1, 0, '2025-10-21 06:47:16', '2025-10-21 06:47:16'),
(63, 'THQ', 'THQ', 'uploads/clients/client_1761029259_68f72c8bcbf2b.png', '', '', 0, 1, 0, '2025-10-21 06:47:39', '2025-10-21 06:47:39'),
(64, 'Tamil Nadu Electricty', 'Goverment', 'uploads/clients/client_1761029302_68f72cb6d3aba.png', '', '', 0, 1, 0, '2025-10-21 06:48:22', '2025-10-21 06:48:22'),
(65, 'Cental Ploytechnic College', 'Education', 'uploads/clients/client_1761370574_68fc61ce332e7.png', '', '', 0, 1, 0, '2025-10-25 05:36:14', '2025-10-25 05:36:14'),
(66, 'Institution Of Management Ghaziabad', 'Education', 'uploads/clients/client_1761370612_68fc61f416a83.png', '', '', 0, 1, 0, '2025-10-25 05:36:52', '2025-10-25 05:36:52'),
(67, 'National Institute Of Technology - Calicut', 'Education', 'uploads/clients/client_1761370636_68fc620ce45e8.png', '', '', 0, 1, 0, '2025-10-25 05:37:16', '2025-10-25 05:37:16'),
(68, 'National Institute Of Technology - Karnataka', 'Education', 'uploads/clients/client_1761370697_68fc6249b38c1.png', '', '', 0, 1, 0, '2025-10-25 05:38:17', '2025-10-25 05:38:17'),
(69, 'Goverment Of Kerala', 'Education', 'uploads/clients/client_1761370725_68fc626528016.png', '', '', 0, 1, 0, '2025-10-25 05:38:45', '2025-10-25 05:38:45'),
(70, 'CUSAT', 'Education', 'uploads/clients/client_1761370745_68fc62793c007.png', '', '', 0, 1, 0, '2025-10-25 05:39:05', '2025-10-25 05:39:05'),
(71, 'University Of Delhi', 'Education', 'uploads/clients/client_1761370769_68fc629144c94.png', '', '', 0, 1, 0, '2025-10-25 05:39:29', '2025-10-25 05:39:29'),
(72, 'National Institute Of Technology - tiruchirappali', 'Education', 'uploads/clients/client_1761370818_68fc62c23df06.png', '', '', 0, 1, 0, '2025-10-25 05:40:18', '2025-10-25 05:40:18'),
(73, 'AIMS New Delhi', 'Education', 'uploads/clients/client_1761370846_68fc62decb639.png', '', '', 0, 1, 0, '2025-10-25 05:40:46', '2025-10-25 05:40:46'),
(74, 'BSNL', 'BSNL', 'uploads/clients/client_1761370873_68fc62f96e394.png', '', '', 0, 1, 0, '2025-10-25 05:41:13', '2025-10-25 05:41:13'),
(75, 'Prasar Bharti', 'Prasar Bharti', 'uploads/clients/client_1761370896_68fc6310850d6.png', '', '', 0, 1, 0, '2025-10-25 05:41:36', '2025-10-25 05:41:36'),
(76, 'Nuclear Power', 'Nuclear Power', 'uploads/clients/client_1761370915_68fc6323ae107.png', '', '', 0, 1, 0, '2025-10-25 05:41:55', '2025-10-25 05:41:55'),
(77, 'Parliament Of India', 'Goverment', 'uploads/clients/client_1761370948_68fc63446c3a3.png', '', '', 0, 1, 0, '2025-10-25 05:42:28', '2025-10-31 14:01:21'),
(78, 'CISF', 'Defence', 'uploads/clients/client_1761370973_68fc635ddde8e.png', '', '', 0, 1, 0, '2025-10-25 05:42:53', '2025-10-25 05:42:53'),
(79, 'BSF', 'Defence', 'uploads/clients/client_1761371004_68fc637c1ab50.png', '', '', 0, 1, 0, '2025-10-25 05:43:24', '2025-10-25 05:43:24'),
(80, 'Punjab National Bank', 'Bank', 'uploads/clients/client_1761371042_68fc63a274a0a.png', '', '', 0, 1, 0, '2025-10-25 05:44:02', '2025-10-25 05:44:02'),
(81, 'Canara Bank', 'Bank', 'uploads/clients/client_1761371065_68fc63b9479d7.png', '', '', 0, 1, 0, '2025-10-25 05:44:25', '2025-10-25 05:44:25'),
(82, 'NTPC', 'NTPC', 'uploads/clients/client_1761371119_68fc63efb53bd.png', '', '', 0, 1, 0, '2025-10-25 05:45:19', '2025-10-25 05:45:19'),
(83, 'SBI', 'Bank', 'uploads/clients/client_1761371136_68fc64003cad4.png', '', '', 0, 1, 0, '2025-10-25 05:45:36', '2025-10-25 05:45:36'),
(84, 'ISRO', 'Defence', 'uploads/clients/client_1761371153_68fc641151255.png', '', '', 0, 1, 0, '2025-10-25 05:45:53', '2025-10-25 05:45:53'),
(85, 'Regional Cancer Center', 'Health Care', 'uploads/clients/client_1761371190_68fc64361e2a7.png', '', '', 0, 1, 0, '2025-10-25 05:46:30', '2025-10-25 05:46:30'),
(86, 'ONGC', 'ONGC', 'uploads/clients/client_1761371229_68fc645d4c3ea.png', '', '', 0, 1, 0, '2025-10-25 05:47:09', '2025-10-25 05:47:09'),
(87, 'INDI AI', 'AI', 'uploads/clients/client_1761371243_68fc646be2596.png', '', '', 0, 1, 0, '2025-10-25 05:47:23', '2025-10-25 05:47:23'),
(88, 'Karnataka State Police', 'Defence', 'uploads/clients/client_1761371274_68fc648a3519c.png', '', '', 0, 1, 0, '2025-10-25 05:47:54', '2025-10-25 05:47:54'),
(89, 'The Indian Express', 'News', 'uploads/clients/client_1761372055_68fc6797d9fb6.png', '', '', 0, 1, 0, '2025-10-25 06:00:55', '2025-10-25 06:00:55'),
(90, 'DTE Energy', 'Energy', 'uploads/clients/client_1761372131_68fc67e31b17b.png', '', '', 0, 1, 0, '2025-10-25 06:02:11', '2025-10-25 06:02:11'),
(91, 'CSIR NAL', 'CSIR', 'uploads/clients/client_1761372155_68fc67fb1bc8d.png', '', '', 0, 1, 0, '2025-10-25 06:02:35', '2025-10-25 06:02:35'),
(92, 'BEML', 'BEML', 'uploads/clients/client_1761372167_68fc6807173ff.png', '', '', 0, 1, 0, '2025-10-25 06:02:47', '2025-10-25 06:02:47'),
(93, 'DIT - Kerala', 'Goverment', 'uploads/clients/client_1761372194_68fc682272487.png', '', '', 0, 1, 0, '2025-10-25 06:03:14', '2025-10-25 06:03:14'),
(94, 'Bharat Electronics', 'Electronics', 'uploads/clients/client_1761372217_68fc6839ceafd.png', '', '', 0, 1, 0, '2025-10-25 06:03:37', '2025-10-25 06:03:37'),
(95, 'ASM Technologies', 'Engineering', 'uploads/clients/client_1761372264_68fc6868289f5.png', '', '', 0, 1, 0, '2025-10-25 06:04:24', '2025-10-25 06:04:24'),
(96, 'Air Force Station Bidar', 'Air Force', 'uploads/clients/client_1761372326_68fc68a64be05.png', '', '', 0, 1, 0, '2025-10-25 06:05:26', '2025-10-25 06:05:26'),
(97, 'The Institute of Mathematical Sciences', 'Education', 'uploads/clients/client_1761372727_68fc6a370288f.png', '', '', 0, 1, 0, '2025-10-25 06:12:07', '2025-10-25 06:12:07'),
(98, 'Kerala State SC Development Department', 'Goverment', 'uploads/clients/client_1761372775_68fc6a670077d.png', '', '', 0, 1, 0, '2025-10-25 06:12:55', '2025-10-25 06:12:55'),
(99, 'Heath Insurance PTA', 'Hospital', 'uploads/clients/client_1761372804_68fc6a8460c4a.png', '', '', 0, 1, 0, '2025-10-25 06:13:24', '2025-10-25 06:13:24');

-- --------------------------------------------------------

--
-- Table structure for table `client_statistics`
--

CREATE TABLE `client_statistics` (
  `id` int(11) NOT NULL,
  `happy_clients` varchar(20) NOT NULL DEFAULT '500+',
  `countries_served` varchar(20) NOT NULL DEFAULT '50+',
  `years_experience` varchar(20) NOT NULL DEFAULT '15+',
  `client_satisfaction` varchar(20) NOT NULL DEFAULT '99%',
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `client_statistics`
--

INSERT INTO `client_statistics` (`id`, `happy_clients`, `countries_served`, `years_experience`, `client_satisfaction`, `is_active`, `created_at`, `updated_at`) VALUES
(1, '10000+', '50+', '36+', '99%', 1, '2025-10-02 17:40:01', '2025-10-08 10:27:04');

-- --------------------------------------------------------

--
-- Table structure for table `home_about`
--

CREATE TABLE `home_about` (
  `id` int(11) NOT NULL,
  `about_title` varchar(255) NOT NULL DEFAULT 'Powering the Future with Green Energy',
  `about_description` text NOT NULL DEFAULT 'The products offered by us are widely admired for their longer functional life, reliable performance and easy installation. We provide customized products to the clients that are designed as per the exact details provided by the clients.',
  `quality_title` varchar(255) NOT NULL DEFAULT 'Quality',
  `quality_description` text NOT NULL DEFAULT 'Quality is our prior aim since the inception of our organization. We use excellent quality material in our entire range of products and further we perform quality inspection of these products under various parameter, Meeting various national and international quality standards.',
  `years_number` varchar(20) NOT NULL DEFAULT '34+',
  `years_title` varchar(255) NOT NULL DEFAULT 'Years of Excellence',
  `years_description` text NOT NULL DEFAULT 'Three decades of innovation in green energy solutions, serving clients across India and globally with unwavering commitment to quality and sustainability.',
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `home_about`
--

INSERT INTO `home_about` (`id`, `about_title`, `about_description`, `quality_title`, `quality_description`, `years_number`, `years_title`, `years_description`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Powering the Future with Green Energy', 'The products offered by us are widely admired for their longer functional life, reliable performance and easy installation. We provide customized products to the clients that are designed as per the exact details provided by the clients.', 'Quality', 'Quality is our prior aim since the inception of our organization. We use excellent quality material in our entire range of products and further we perform quality inspection of these products under various parameter, Meeting various national and international quality standards.', '36+', 'Years of Excellence', 'Three decades of innovation in green energy solutions, serving clients across India and globally with unwavering commitment to quality and sustainability.', 1, '2025-10-02 17:40:01', '2025-10-19 08:02:22');

-- --------------------------------------------------------

--
-- Table structure for table `home_hero`
--

CREATE TABLE `home_hero` (
  `id` int(11) NOT NULL,
  `hero_title` varchar(255) NOT NULL DEFAULT 'Perpetual Power',
  `hero_subtitle` varchar(255) NOT NULL DEFAULT 'Services Private Limited',
  `hero_description` text NOT NULL DEFAULT 'Manufacturing, Sales and Services – India & Global presence',
  `hero_product_list` text NOT NULL DEFAULT 'Online UPS | Solar UPS | ESS | Datacenter solution | Batteries | Stabilizer | Inverters',
  `hero_image` varchar(500) DEFAULT 'assests/hero.jpg',
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `home_hero`
--

INSERT INTO `home_hero` (`id`, `hero_title`, `hero_subtitle`, `hero_description`, `hero_product_list`, `hero_image`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Perpetual Power', 'Services Private Limited', 'Manufacturing, Sales and Services – India & Global presence', 'Online UPS | Solar UPS | ESS | Datacenter solution | Batteries | Stabilizer | Inverters', 'http://localhost/power/http://localhost/power/assests/hero.jpg', 1, '2025-10-02 17:40:01', '2025-10-08 12:05:28');

-- --------------------------------------------------------

--
-- Table structure for table `pdf`
--

CREATE TABLE `pdf` (
  `id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `pdf_title` varchar(255) NOT NULL,
  `pdf_description` text DEFAULT NULL,
  `pdf_location` varchar(500) NOT NULL,
  `pdf_type` enum('manual','specification','brochure','datasheet','other') DEFAULT 'other',
  `file_size` int(11) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `display_order` int(11) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pdf`
--

INSERT INTO `pdf` (`id`, `product_id`, `pdf_title`, `pdf_description`, `pdf_location`, `pdf_type`, `file_size`, `is_active`, `display_order`, `created_at`, `updated_at`) VALUES
(1, 12, 'PPPSL-Servo', '', 'uploads/pdfs/pdf_1761302344_68fb574839a1c.pdf', 'other', 135275, 1, 0, '2025-10-24 10:39:04', '2025-10-24 10:39:04'),
(2, 16, 'PTX series 160-600KVA', '', 'uploads/pdfs/pdf_1761302773_68fb58f57cf99.pdf', 'other', 2937170, 1, 0, '2025-10-24 10:46:13', '2025-10-24 10:46:13'),
(3, 27, 'LX _IT_ Series 6-30KVA', '', 'uploads/pdfs/pdf_1761367730_68fc56b25f758.pdf', 'other', 2266270, 1, 0, '2025-10-25 04:48:50', '2025-10-25 04:48:50'),
(4, 26, 'PPX SERIES 3-30KVA', '', 'uploads/pdfs/pdf_1761367785_68fc56e995fff.pdf', 'other', 2212594, 1, 0, '2025-10-25 04:49:45', '2025-10-25 04:49:45'),
(5, 28, 'DX Series 6-30KVA', '', 'uploads/pdfs/pdf_1761368011_68fc57cb33f12.pdf', 'other', 2235452, 1, 0, '2025-10-25 04:53:31', '2025-10-25 04:53:31'),
(6, 29, 'PT series 10-80KVA', '', 'uploads/pdfs/pdf_1761368217_68fc58994208e.pdf', 'other', 3038371, 1, 0, '2025-10-25 04:56:57', '2025-10-25 04:56:57'),
(7, 30, 'PPM UPS', '', 'uploads/pdfs/pdf_1761368448_68fc5980aba0a.pdf', 'other', 6072135, 1, 0, '2025-10-25 05:00:48', '2025-10-25 05:00:48'),
(8, 31, 'PPLI Series 400-3000VA', '', 'uploads/pdfs/pdf_1761368687_68fc5a6f12c9c.pdf', 'other', 2016255, 1, 0, '2025-10-25 05:04:47', '2025-10-25 05:04:47'),
(9, 32, 'LX _IT_Series 1-3KVA', '', 'uploads/pdfs/pdf_1761368857_68fc5b19c348d.pdf', 'other', 3294703, 1, 0, '2025-10-25 05:07:37', '2025-10-25 05:07:37'),
(10, 17, 'PT series 100-200KVA', '', 'uploads/pdfs/pdf_1761368941_68fc5b6d7ded0.pdf', 'other', 3220454, 1, 0, '2025-10-25 05:09:01', '2025-10-25 05:09:01'),
(11, 15, 'DX Series 6-30KVA', '', 'uploads/pdfs/pdf_1761369000_68fc5ba87f81f.pdf', 'other', 2235452, 1, 0, '2025-10-25 05:10:00', '2025-10-25 05:10:00'),
(12, 13, 'DX Series 1-3KVA', '', 'uploads/pdfs/pdf_1761369051_68fc5bdb7b710.pdf', 'other', 2402731, 1, 0, '2025-10-25 05:10:51', '2025-10-25 05:10:51'),
(13, 11, 'Solar_PCC-MPPT_DS', '', 'uploads/pdfs/pdf_1761369116_68fc5c1c9cd5c.pdf', 'other', 157081, 1, 0, '2025-10-25 05:11:56', '2025-10-25 05:11:56'),
(14, 10, 'PPPSL-FCBC', '', 'uploads/pdfs/pdf_1761369168_68fc5c50cece7.pdf', 'other', 214629, 1, 0, '2025-10-25 05:12:48', '2025-10-25 05:12:48'),
(15, 2, 'PPPSL_Solar_8kw_10kw_12kw', '', 'uploads/pdfs/pdf_1761369193_68fc5c698854f.pdf', 'other', 120150, 1, 0, '2025-10-25 05:13:13', '2025-10-25 05:13:13'),
(16, 9, 'PPPSL_Solar_8kw_10kw_12kw', '', 'uploads/pdfs/pdf_1761369211_68fc5c7bb6c42.pdf', 'other', 120150, 1, 0, '2025-10-25 05:13:31', '2025-10-25 05:13:31');

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `id` int(11) NOT NULL,
  `product_title` varchar(255) NOT NULL,
  `product_category` varchar(100) NOT NULL,
  `product_description` text DEFAULT NULL,
  `product_features` text DEFAULT NULL,
  `product_image_1` varchar(500) NOT NULL,
  `product_image_2` varchar(500) DEFAULT NULL,
  `specification_image_1` varchar(500) DEFAULT NULL,
  `specification_image_2` varchar(500) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `display_order` int(11) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`id`, `product_title`, `product_category`, `product_description`, `product_features`, `product_image_1`, `product_image_2`, `specification_image_1`, `specification_image_2`, `is_active`, `display_order`, `created_at`, `updated_at`) VALUES
(2, 'PPPSL-Solar Inverter', 'Solar', 'Solar Inverter', 'IP66 Certified Enclosure – Ensures complete protection against dust and powerful water jets, suitable for harsh environments.\r\nUser-Friendly HMI LCD Design – Simplifies system configuration and real-time monitoring.\r\nSupports Energy Storage from Generator – Enables flexible energy input sources for off-grid or hybrid setups.\r\nDual Inputs and Dual Outputs – Facilitates smart energy management and system reliability.\r\nBuilt-in Wi-Fi with Mobile App – Allows easy remote monitoring and control via Smartphone.\r\n150% Unbalanced Load Support – Handles demanding load conditions efficiently.\r\nUser-Adjustable Charging Current and Voltage – Provides customizable charging settings for different battery types.\r\nReserved Communication Port for BMS (RS485) – Supports seamless battery management system integration.\r\nParallel Operation up to 6 Units – Scalable design for higher capacity and redundancy.', 'uploads/products/product_1759639108_68e1f64472fc3_product_image_1.jpeg', 'uploads/products/product_1759639108_68e1f64473492_product_image_2.jpeg', 'uploads/products/product_1759639108_68e1f6447355a_specification_image_1.png', 'uploads/products/product_1759639108_68e1f64473610_specification_image_2.png', 1, 0, '2025-10-05 04:38:28', '2025-10-13 08:46:13'),
(9, 'PPPSL-Solar Inverter', 'Solar', 'PPPSL-Solar Inverter', 'IP66 Certified Enclosure – Ensures complete protection against dust and powerful water jets, suitable for harsh environments.\r\nUser-Friendly HMI LCD Design – Simplifies system configuration and real-time monitoring.\r\nSupports Energy Storage from Generator – Enables flexible energy input sources for off-grid or hybrid setups.\r\nDual Inputs and Dual Outputs – Facilitates smart energy management and system reliability.\r\nBuilt-in Wi-Fi with Mobile App – Allows easy remote monitoring and control via Smartphone.\r\n150% Unbalanced Load Support – Handles demanding load conditions efficiently.\r\nUser-Adjustable Charging Current and Voltage – Provides customizable charging settings for different battery types.\r\nReserved Communication Port for BMS (RS485) – Supports seamless battery management system integration.\r\nParallel Operation up to 6 Units – Scalable design for higher capacity and redundancy.', 'uploads/products/product_1759919357_68e63cfd7846b_product_image_1.png', 'uploads/products/product_1759919357_68e63cfd785b6_product_image_2.png', 'uploads/products/product_1759919357_68e63cfd7866c_specification_image_1.png', 'uploads/products/product_1759919357_68e63cfd78763_specification_image_2.png', 1, 0, '2025-10-08 10:29:17', '2025-10-13 08:46:22'),
(10, 'PPPSL-Float cum Boost Charger', 'Boost Charger', 'Float Cum Boost Charger', 'Compact Design\r\nHighly Effective Performance\r\nModular Type – Easy to Upgrade \r\nAnalog Controller \r\nAssured Quality and Reliability \r\nCapable of Charging Any Battery Bank \r\nWide Input Voltage Range \r\nPotential-Free Contacts for Remote Fault Annunciation \r\nInput High Voltage Disconnect (HVD)\r\nBattery Low Voltage Disconnect (LVD)', 'uploads/products/product_1759919880_68e63f08e22f0_product_image_1.png', 'uploads/products/product_1759919880_68e63f08e27a9_product_image_2.png', 'uploads/products/product_1759919880_68e63f08e2861_specification_image_1.png', NULL, 1, 0, '2025-10-08 10:38:00', '2025-10-19 08:03:03'),
(11, 'PPPSL-Solar Charge Controller', 'Solar', 'MPPT Technology with DSP Controller for Maximum Efficiency', 'Intelligent Maximum Power Point Tracking (MPPT) Technology – Ensures maximum solar energy harvest under all conditions.\r\nBuilt-in High-Performance DSP Controller – Enhances system reliability and control precision.\r\nAutomatic Battery Voltage Detection (Only for 600W and 3KW models)– Simplifies installation and configuration.\r\nBattery Temperature Sensor (BTS) (Only for 3KW model) – Automatically adjusts charging parameters for improved battery life.\r\nThree-Stage Charging – Maximizes battery performance and longevity.\r\nAutomatic Load Detection – Provides seamless load management.\r\nMulti-Functional LCD Display – Shows real-time system status and detailed operating data.\r\nReverse Polarity Protection – Prevents damage due to incorrect connections of solar panel or battery.\r\nOvercharge and Overload Protection – Ensures system safety and battery protection.\r\nCompatible with Various Battery Types – Offers flexibility for different application needs.', 'uploads/products/product_1759920233_68e64069ed1e6_product_image_1.png', 'uploads/products/product_1759920233_68e64069ed6f0_product_image_2.png', 'uploads/products/product_1759920233_68e64069ed8d5_specification_image_1.png', NULL, 1, 0, '2025-10-08 10:43:53', '2025-10-13 08:56:46'),
(12, 'PPPSL-Servo Voltage Stabilizer', 'Servo', 'Optimum performance of any electrical or electronic equipment is highly dependent on the stability of the applied mains voltage. Wide deviations from the normal voltage, both on the higher side and lower side, can produce harmful effects.', 'Corrects voltage automatically and continuously.\r\nInduction motors operate at high efficiency when supplied with constant voltage.\r\nProtects costly equipment from the menace of high/low voltage, thus cutting down\r\nmaintenance costs.\r\nReduces production losses and improves overall plant efficiency.\r\nIncreases productivity.\r\nEligible for 100% depreciation as per Income Tax Act.\r\nReduces MDI (Maximum Demand Indicator) and saves power. Reduces electricity bills by\r\napproximately 15% (subject to input voltage variation, loading, and operating hours).Saves\r\non diesel costs, as generators are not required to run during high/low voltage conditions.\r\nThe average payback period for a Servo Controlled Voltage Stabilizer, due to its high\r\nenergy-saving capability, is approximately 18 months. Fast correction rate with very high\r\nefficiency.\r\nOperates over a wide input frequency range with no waveform distortion.\r\nSpecially designed high-performance I.C.-based control circuit for ultra-high reliability.\r\nAuto/Manual operation facility.\r\nOver-voltage and under-voltage indicators.\r\nOutput voltage adjustability provided on the panel.\r\nUnaffected by Load Power Factor.\r\nPlug-in type glass-epoxy control cards designed for easy online serviceability.\r\nAll components are of reputed make, conforming to relevant IS/BS standards.\r\nEasy accessibility from all four sides.\r\nStabilizers are subjected to routine and type tests as per latest ISO standards (ISO: 9815–\r\n94).', 'uploads/products/product_1759920445_68e6413deb8fe_product_image_1.png', 'uploads/products/product_1759920445_68e6413debd2b_product_image_2.png', 'uploads/products/product_1759920445_68e6413debe0a_specification_image_1.png', NULL, 1, 0, '2025-10-08 10:47:25', '2025-10-13 08:57:11'),
(13, 'DX Series Single Phase UPS 1KVA~3KVA', 'UPS', 'Perpetual Power DX Series is a state-of-the-art single-phase UPS system designed for mission-critical power protection. With an active power output efficiency of up to 90% and operating efficiency up to 96.54%, the DX Series delivers superior performance with minimal energy loss. Built with advanced ABM (Advanced Battery Management) technology, the DX Series ensures extended battery life, intelligent charging, and reliable long-duration backup. Its compact design, robust architecture, and user-friendly interface make it ideal for applications across IT, healthcare, industrial, and commercial sectors.', 'High-Frequency Online Double Conversion Technology.\r\nDSP (Digital Signal Processor) Control Technology.\r\nActive Power Factor Correction – Input power factor up to 0.99.\r\nHigh Output Power Factor – 0.9 to 1.0 for improved load handling.\r\nWide Input Voltage Range – 110–300 VAC.\r\nWide Input Frequency Range – 40–70 Hz.\r\nAuto Sensing Frequency – Supports both 50Hz and 60Hz input.\r\nFrequency Conversion Mode – 50Hz ⇄ 60Hz.\r\nCold Start Function – Enables UPS to start without mains power.\r\nRear Ventilation Design with Variable Speed Fan for better thermal management.\r\nEffective Software and Hardware Protection.\r\nQuick & Stable Charging – 90% battery capacity restored within 4 hours (Standard .Models)\r\nAdvanced Battery Management (ABM) – Prolongs battery life.\r\nLinear Derated at Low Input Voltage – Reduces unnecessary battery usage.\r\nConfigurable Delayed Start – When mains power is restored.\r\nMulti-Function LCD Display – Allows setting and viewing.\r\nOutput voltage\r\nEnd of Discharge (EOD) voltage\r\nAuto-start\r\nBypass mode\r\nECO mode.\r\nFrequency conversion mode\r\nMulti-Platform Communication\r\nStandard: RS232.\r\nOptional Add-Ons (for 1–3KVA Models)\r\nUSB / RS485 Cards\r\nAS400 Dry Contact Card\r\nSNMP Card\r\nSMS Alarm Module\r\nEPO (Emergency Power Off) Function\r\n12A High-Capacity Charger', 'uploads/products/product_1759921041_68e643916f5a7_product_image_1.png', 'uploads/products/product_1759921041_68e643916faf1_product_image_2.png', 'uploads/products/product_1759921041_68e643916fbc1_specification_image_1.png', NULL, 1, 0, '2025-10-08 10:57:21', '2025-10-13 08:49:54'),
(15, 'DX Series 1-1 Phase & 3-1 Phase UPS', 'UPS', 'Perpetual Power proudly presents the DX Series Online UPS-a high-performance, fully digital uninterruptible power supply designed for critical power protection. Engineered with advanced DSP (Digital Signal Processor) control technology, the DX Series delivers precise and intelligent power management. The system features a robust online double conversion topology, ensuring continuous and clean power delivery without interruption. Its DC/AC inverter utilizes cutting-edge SPWM (Sinusoidal Pulse Width Modulation) technology, integrated IGBT power modules, and an output isolation transformer to ensure high efficiency, superior waveform quality, and complete electrical isolation for sensitive equipment.', 'High frequency on\r\nHigh frequency on-line double conversion technology\r\nline double conversion technology\r\nAdvanced DSP and 3\r\nAdvanced DSP and 3-level technology\r\nOutput power factor\r\nOutput power factor - 0.9/1.0\r\ne power factor correction(APFC)\r\nActive power factor correction(APFC)\r\nHigh efficiency 95%\r\nHigh efficiency 95% (up to 98% in ECO mode)\r\nAdvanced digital\r\nAdvanced digital parallel technology\r\nWide input voltage range\r\ne input voltage range (110~300VAC)\r\nFrequency range\r\nFrequency range (40~70Hz)\r\n50/60Hz frequency auto sensing\r\n50/60Hz frequency auto sensing\r\nTwo modes of frequency conversion Flexible battery configuration\r\nTwo modes of frequency conversion Flexible battery configuration\r\nTwo modes of frequency conversion Flexible battery configuration\r\n(settable10-20 Pcs batteries\r\n20 Pcs batteries )\r\nDigitally controlled charger\r\nDigitally controlled charger\r\nHigh charging cu\r\nHigh charging current available (Max.12A)\r\nCharging voltage and current configured by demands\r\nCharging voltage and current configured by demands\r\nCharging voltage and current configured by demands\r\nrating in low voltage input reducing battery discharging\r\nrating in low voltage input reducing battery discharging\r\nLines are rating in low voltage input reducing battery discharging\r\ntimes, extending the service life of battery\r\ntimes, extending the service life of battery.', 'uploads/products/product_1759921475_68e645436ead5_product_image_1.png', 'uploads/products/product_1759921475_68e645436ee6c_product_image_2.png', 'uploads/products/product_1759921475_68e645436eedb_specification_image_1.png', NULL, 1, 0, '2025-10-08 11:04:35', '2025-10-13 08:52:07'),
(16, 'PTX Series', 'UPS', 'Perpetual Power proudly presents the PTX Series, a true double-conversion online industrial UPS built on the advanced PTX platform. Drawing upon decades of expertise in power electronics across sectors such as highways, tunneling, manufacturing, and the energy industry, the PTX Series is engineered for demanding environments. This series utilizes an IGBT rectifier paired with a built-in isolation transformer, delivering exceptional electrical safety, high system availability, and reliable performance. It ensures a stable and uninterrupted power supply for critical operations across industries including finance, transportation, telecommunications, and manufacturing. The PTX Series stands out for its robust architecture and dependable operation, making it an ideal choice for environments where power continuity and safety are non-negotiable.', 'Double Benchmark designed power System .\r\nReliability and safety Protection .\r\nSuperior Generator compatibility .\r\nABM (Advanced Battery Management)Technology .\r\nIGBT based rectifier .\r\nStrong load capacity and no switching time needed during the output. \r\nPower Supply Mode : 3-phase in / 3-phase out .\r\nPluggable power module design with front access to decrease MTTR (Mean Time To Repair), parallel redundancy capability for power guarantee .\r\nParallel operation with common battery. \r\nPower walk-in function. \r\nDual-mains inputs. \r\nBuilt-in 4 switches including Mains input, bypass input, output and maintenance bypass switch. \r\nFlexible battery configuration and adjustable charging current. \r\nOutput power factor 0.9. \r\nActive power factor correction in all phases. \r\nBuilt-in 7\" touch LCD +LED screen for comprehensive information. \r\nEmergency power off function (EPO). \r\n50Hz/60Hz frequency converter mode.', 'uploads/products/product_1760345148_68ecbc3cc7ea4_product_image_1.png', 'uploads/products/product_1760345148_68ecbc3cc8552_product_image_2.png', 'uploads/products/product_1760345148_68ecbc3cc85b4_specification_image_1.png', 'uploads/products/product_1760345148_68ecbc3cc86a1_specification_image_2.png', 1, 0, '2025-10-13 08:45:48', '2025-10-13 08:52:15'),
(17, 'PT33 Series', 'UPS', 'Perpetual Power presents the PT Series Online UPS-a high-performance, fully digital uninterruptible power supply featuring advanced DSP (Digital Signal Processing) control technology. The system utilizes an online double-conversion topology to ensure maximum power reliability. Its DC/AC conversion is based on SPWM (Sinusoidal Pulse Width Modulation) technology, utilizing high-efficiency IGBT power modules and an output isolation transformer for enhanced performance and protection.', 'Double Benchmark designed power System.\r\nReliability and safety Protection.\r\nSuperior Generator compatibility. \r\nABM Technology Strong load capacity and no switching time needed during the output. \r\nPower Supply Mode : 3-phase in & 3-phase out,\r\nPluggable power module design with front access to decrease MTTR, parallel redundancy capability for power guarantee. \r\nParallel operation with common battery. \r\nPower walk-in function. \r\nDual-mains inputs. \r\nBuilt-in 4 switches including Mains input, bypass input, output and maintenance bypass switch. \r\nFlexible battery configuration and adjustable charging current. \r\nOutput power factor 1. \r\n Active power factor correction in all phases. \r\n Built-in 7\" touch LCD screen for comprehensive information. \r\n Emergency power off function(EPO). \r\n50Hz/60Hz frequency converter mode.', 'uploads/products/product_1760345761_68ecbea1ba585_product_image_1.png', 'uploads/products/product_1760345761_68ecbea1bae37_product_image_2.png', 'uploads/products/product_1760345761_68ecbea1baf52_specification_image_1.png', 'uploads/products/product_1760345761_68ecbea1bb00f_specification_image_2.png', 1, 0, '2025-10-13 08:56:01', '2025-10-13 08:56:12'),
(26, 'PPX Series 3 KVA - 30 KVA', 'high-frequency-ups', 'Perpetual Power proudly presents the PPX Series — a Made-in-India high-performance UPS solution, designed for critical power applications across various industry segments. The PPX Series features a galvanized output isolation transformer for superior electrical safety and a high-efficiency IGBT-mounted inverter. This advanced single-phase UPS system delivers up to 90% active power output and achieves up to 96.54% efficiency, making it ideal for sensitive and high-demand equipment. With architecture built on the foundation of our successful DX Series, the PPX Series integrates.', 'Reliability & sustainability built for long-term durability and performance, the PPX Series supports sustainable energy usage while maintaining high uptime reliability.\r\nDouble Benchmark Designed Power System engineered with dual-benchmark architecture to ensure consistent, high-quality power output across all conditions.\r\nHRC Safety Device (High Rupturing Capacity Fuse) Incorporates HRC fuses for enhanced safety and protection against over current or short-circuit conditions, ensuring secure operation.\r\ni² Technology (Intelligent Inverter Technology) Advanced inverter technology ensures efficient power conversion, smart load management, and real-time system optimization.\r\nAdvanced Battery Management (ABM) Technology.\r\nRobust design and durable construction.\r\nUser-friendly operation.\r\nExtended backup performance.\r\nCost-Effective & Economical offers industry-leading performance at an affordable price point, making it an ideal solution for businesses seeking both quality and value.', 'uploads/products/product_1761064408_68f7b5d88200d_product_image_1.png', 'uploads/products/product_1761064408_68f7b5d88257a_product_image_2.png', 'uploads/products/product_1761064408_68f7b5d88279f_specification_image_1.png', 'uploads/products/product_1761064408_68f7b5d8828ac_specification_image_2.png', 1, 0, '2025-10-21 16:33:28', '2025-10-21 16:33:28'),
(27, 'LX(IT) Series 1-1Phase & 3-1Phase UPS', 'high-frequency-ups', 'Perpetual Power LX (IT) Series is a high-efficiency, single-phase UPS solution engineered to deliver up to 90% active power output with an impressive efficiency of up to 96.54%. Designed for critical power applications across various industries, it ensures reliable protection for sensitive equipment and uninterrupted power supply during outages. The LX IT Series stands out with its robust architecture, user-friendly design, and integrated ABM (Advanced Battery Management) technology, which enhances battery life and system performance. With long backup capability and ease of operation, it is the ideal choice for IT, telecom, medical, and industrial environments requiring continuous and stable power.', 'Single/single-phase, three/single-phase model switch on-line double conversion technology.\r\nDSP (Digital Signal Processors) technology.\r\nSuitable for all kinds of loads (resistive, inductive and non-linear loads etc)\r\nHigh overload capability (up to 150%).\r\nBy pass dual DSP control design to enhance more reliability (06-30KVA)\r\nSupports dual input, hot standby in series.\r\nRedundant & parallel able with advanced parallel current-sharing control technology.\r\nCold start and mains start function.\r\nHigh charging capability: 2A/4A/6A/8A/10A/12A selectable (standard), 14A/16A/18A/20A/22A/24A selectable (options).\r\nStandard configuration input isolation transformer.\r\nSuperior protection (surges, short-circuit, over voltages, under voltages, overcharge, reverse connection protection etc.).\r\nAdvanced communications (RS232 and USB ports (standard), SNMP, dry contacts and RS 485(options).', 'uploads/products/product_1761367596_68fc562cb94a0_product_image_1.png', 'uploads/products/product_1761367596_68fc562cb9808_product_image_2.png', 'uploads/products/product_1761367596_68fc562cb9874_specification_image_1.png', NULL, 1, 0, '2025-10-25 04:46:36', '2025-10-25 04:46:36'),
(28, 'DX Series 6KVA-30KVA', 'high-frequency-ups', 'Perpetual Power proudly presents the DX Series Online UPS-a high-performance, fully digital uninterruptible power supply designed for critical power protection. Engineered with advanced DSP (Digital Signal Processor) control technology, the DX Series delivers precise and intelligent power management. The system features a robust online double conversion topology, ensuring continuous and clean power delivery without interruption. Its DC/AC inverter utilizes cutting-edge SPWM (Sinusoidal Pulse Width Modulation) technology, integrated IGBT power modules, and an output isolation transformer to ensure high efficiency, superior waveform quality, and complete electrical isolation for sensitive equipment.', 'High frequency on-line double conversion technology.\r\nAdvanced DSP and 3-level technology.\r\nOutput power factor - 0.9/1.0.\r\nActive power factor correction(APFC).\r\nHigh efficiency 95% (up to 98% in ECO mode).\r\nAdvanced digital parallel technology.\r\nWide input voltage range (110~300VAC).\r\nFrequency range (40~70Hz).\r\n50/60Hz frequency auto sensing.\r\nAbility to switch on the UPS with batteries.', 'uploads/products/product_1761367924_68fc5774ef009_product_image_1.png', 'uploads/products/product_1761367924_68fc5774ef2bd_product_image_2.png', 'uploads/products/product_1761367924_68fc5774ef37f_specification_image_1.png', NULL, 1, 0, '2025-10-25 04:52:04', '2025-10-25 04:52:04'),
(29, 'PT Series 10KVA - 80KVA', 'high-frequency-ups', 'Perpetual Power presents the PT Series Online UPS-a high-performance, fully digital uninterruptible power supply featuring advanced DSP (Digital Signal Processing) control technology. The system utilizes an online double-conversion topology to ensure maximum power reliability. Its DC/AC conversion is based on SPWM (Sinusoidal Pulse Width Modulation) technology, utilizing high-efficiency IGBT power modules and an output isolation transformer for enhanced performance and protection.', 'Double Benchmark designed power System.\r\nReliability and safety Protection.\r\nSuperior Generator compatibility.\r\nABM Technology.\r\nStrong load capacity and no switching time needed during the output.\r\nPower Supply Mode : 3-phase in/3-phase out\r\nPluggable power module design with front access to decrease MTTR, parallel\r\nredundancy capability for power guarantee\r\nParallel operation with common battery\r\nPower walk-in function\r\nDual-mains inputs.\r\nBuilt-in 4 switches including Mains input, bypass input, output and maintenance bypass switch.\r\nFlexible battery configuration and adjustable charging current.\r\nOutput power factor 1.\r\nActive power factor correction in all phases.\r\nBuilt-in 7\" touch LCD screen for comprehensive information.\r\nEmergency power off function(EPO).\r\n50Hz/60Hz frequency converter mode.', 'uploads/products/product_1761368145_68fc585175662_product_image_1.png', 'uploads/products/product_1761368145_68fc585175a38_product_image_2.png', 'uploads/products/product_1761368145_68fc585175c23_specification_image_1.png', NULL, 1, 0, '2025-10-25 04:55:45', '2025-10-25 04:55:45'),
(30, 'PPM Series Modular UPS 20 KVA - 1200 KVA', 'high-frequency-ups', 'Perpetual Power proudly presents the PPM Series, a true double-conversion online industrial UPS built on the advanced PPM platform. Drawing upon decades of expertise in power electronics across sectors such as highways, tunneling, manufacturing, and the energy industry, the PPM Series is engineered for demanding environments. Our products are engineered with next-generation technology, designed to support the vision of a greener, more sustainable world. Since our inception, our core values have been centered and customer satisfaction.', 'High efficiency online double conversion technology, power is applied with online double conversion technology to reach its high performance over 96.54% at 100% load. It significantly reduces overall Total cost of Ownership (TCO).\r\nHigh scalability DSP control provides an improved solution with high performance Integrated with modular design and parallel technology. Power simplifies future power expansion.\r\nUnity Output power factor Power delivers unity output power (KVA=KW) providing the maximum power capacity to mission critical loads. It satisfies the requirements of the latest servers and optimizes IT investment with every penny.\r\nModular design lowers MTTR modular design is applied in power module. STS module and battery module. It will simplify maintenance and replacement with low MTTR (Mean Time to Repair/Recovery).\r\nEase of installation and maintenance built in maintenance bypass assures continuous power to critical loads during UPS maintenance. Besides to facilitate installation and maintenance, all panel control and connectors are front accessibility.\r\nFlexible battery configuration adapts different applications. Battery numbers can be adjusted flexibly. It will adapt different power demands and shorten system down time. Battery voltage can be set from 32 to 40 pieces per string.\r\nHighly reliable operation with redundant power supply in STS, power provides 2 power supplies in STS, ensuring no risk of shutdown.\r\nUser adjustable charging current power provides maximum 8A or 6A charging current for every power module and its user adjustable based on requirement.\r\nHigh over load capability power supports 110% overload for 30 minutes, 125% for 10 minutes and 150% for 1 minute.\r\nScalable architecture allows you to optimize cost expense to meet power demands by vertically expanding in a single rack enclosure from 30KVA to 300 KVA and achieve N+1 or N+X redundancy in the same rack + Power also supports horizontal expansion by 1+1 cabinet parallel operation.\r\nGraphics 5.7” LCD design for easy management designed for easy management the intuitive design of 5.7” graphic LCD display enhances the read ability of identified and advance configuration.', 'uploads/products/product_1761368394_68fc594aee5b9_product_image_1.png', 'uploads/products/product_1761368394_68fc594aee982_product_image_2.png', 'uploads/products/product_1761368394_68fc594aeebf0_specification_image_1.png', 'uploads/products/product_1761368394_68fc594aeedcb_specification_image_2.png', 1, 0, '2025-10-25 04:59:54', '2025-10-25 04:59:54'),
(31, 'PPLI Series 1-1Phase Line Interactive UPS', 'high-frequency-ups', 'Perpetual Power presents the PPLI Series Line-Interactive UPS, a high-performance, fully digital uninterruptible power supply powered by advanced microprocessor control technology. The system employs a reliable line-interactive topology with intelligent voltage regulation, while its DC/AC converter adopts advanced SPWM technology for efficient and stable power output.', 'Reliability and Safety Protection.\r\nMicroprocessor – Based Digital Control.\r\nDisplay selectable LED or LCD.\r\nPower On self test.\r\nBoost and Buck AVR for voltage stabilization.\r\nPower Supply Mode: 1-phase in/1-phase out.', 'uploads/products/product_1761368635_68fc5a3ba76fc_product_image_1.png', 'uploads/products/product_1761368635_68fc5a3ba781d_product_image_2.png', 'uploads/products/product_1761368635_68fc5a3ba78c0_specification_image_1.png', NULL, 1, 0, '2025-10-25 05:03:55', '2025-10-25 05:03:55'),
(32, 'LX (IT) Series Single Phase UPS 1KVA-3KVA', 'high-frequency-ups', 'Perpetual Power LX (IT) Series is a high-efficiency, single-phase UPS solution designed specifically for critical power applications across diverse sectors. Delivering up to 90% active power output and achieving efficiency as high as 96.54%, the LX IT Series offers reliable, cost-effective performance with minimal energy loss. Built with a focus on advanced architecture, the LX (IT) Series combines Active Battery Management (ABM) technology and a user-friendly design to ensure superior reliability, easy operation, and extended backup performance. Whether used in IT infrastructure, medical systems, telecom, or other mission-critical environments, the LX IT Series stands out for its exceptional quality, smart energy management, and long-lasting power delivery.', 'High-Frequency Online Double Conversion Technology Provides true isolation and uninterrupted, clean power delivery.\r\nDSP (Digital Signal Processor) Control Technology Enables real-time system control with enhanced accuracy and performance.\r\nActive Power Factor Correction\r\nOutput Power Factor 0.9 – 1.0 delivers more usable power for connected equipment.\r\nWide Input Voltage Range: 110–300VAC Operates effectively under varying utility conditions.\r\nInput Frequency Range: 40–70 Hz Suitable for fluctuating frequency environments.\r\nAuto Frequency Sensing Automatically detects and adjusts to 50/60 Hz power sources.\r\nFrequency Conversion Function Supports 50Hz/60Hz conversion as needed.\r\nCold Start Capability Allows the UPS to start directly on battery without utility power.\r\nRear Ventilation Design & Variable Speed Fan Enhances cooling efficiency and reduces noise.\r\nAdvanced Battery Management (ABM) Prolongs battery life and improves backup performance.\r\nQuick & Stable Charging Restores up to 90% battery capacity in 4 hours (standard models).\r\nLinear Derated at Low Input Voltage Minimizes unnecessary battery discharges and extends battery service life.\r\nSettable Delayed Start on Mains Recovery Reduces load impact on the generator or grid upon power restoration.\r\nLCD Control Panel with Multi-Function Settings Easily configures output voltage, EOD (End of Discharge), auto-start, bypass mode, ECO mode, and frequency conversion mode.\r\nMultiple Communication Interfaces Standard: RS232 Optional: USB, RS485, SNMP, AS400 dry contacts, EPO function, SMS alarms\r\nOptional 12A High Current Charger (Available for 1–3 KVA models)', 'uploads/products/product_1761368815_68fc5aefb7d28_product_image_1.png', 'uploads/products/product_1761368815_68fc5aefb7f7a_product_image_2.png', 'uploads/products/product_1761368815_68fc5aefb802e_specification_image_1.png', NULL, 1, 0, '2025-10-25 05:06:55', '2025-10-25 05:06:55');

-- --------------------------------------------------------

--
-- Structure for view `active_certifications`
--
DROP TABLE IF EXISTS `active_certifications`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `power`.`active_certifications`  AS SELECT `power`.`certifications`.`id` AS `id`, `power`.`certifications`.`certificate_title` AS `certificate_title`, `power`.`certifications`.`certificate_description` AS `certificate_description`, `power`.`certifications`.`certificate_image` AS `certificate_image`, `power`.`certifications`.`certificate_issuer` AS `certificate_issuer`, `power`.`certifications`.`issue_date` AS `issue_date`, `power`.`certifications`.`expiry_date` AS `expiry_date`, `power`.`certifications`.`certificate_number` AS `certificate_number`, `power`.`certifications`.`display_order` AS `display_order`, `power`.`certifications`.`created_at` AS `created_at`, `power`.`certifications`.`updated_at` AS `updated_at` FROM `power`.`certifications` WHERE `power`.`certifications`.`is_active` = 1 ORDER BY `power`.`certifications`.`display_order` ASC, `power`.`certifications`.`created_at` DESC ;

-- --------------------------------------------------------

--
-- Structure for view `active_clients`
--
DROP TABLE IF EXISTS `active_clients`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `power`.`active_clients`  AS SELECT `power`.`clients`.`id` AS `id`, `power`.`clients`.`client_name` AS `client_name`, `power`.`clients`.`client_industry` AS `client_industry`, `power`.`clients`.`client_logo` AS `client_logo`, `power`.`clients`.`client_description` AS `client_description`, `power`.`clients`.`client_website` AS `client_website`, `power`.`clients`.`is_featured` AS `is_featured`, `power`.`clients`.`display_order` AS `display_order`, `power`.`clients`.`created_at` AS `created_at`, `power`.`clients`.`updated_at` AS `updated_at` FROM `power`.`clients` WHERE `power`.`clients`.`is_active` = 1 ORDER BY `power`.`clients`.`is_featured` DESC, `power`.`clients`.`display_order` ASC, `power`.`clients`.`created_at` DESC ;

-- --------------------------------------------------------

--
-- Structure for view `active_products`
--
DROP TABLE IF EXISTS `active_products`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `power`.`active_products`  AS SELECT `power`.`products`.`id` AS `id`, `power`.`products`.`product_title` AS `product_title`, `power`.`products`.`product_category` AS `product_category`, CASE WHEN `power`.`products`.`product_category` = 'solar-inverter' THEN 'Solar Inverter' WHEN `power`.`products`.`product_category` = 'lifepo4-battery' THEN 'LiFePO4 Battery' WHEN `power`.`products`.`product_category` = 'high-frequency-ups' THEN 'High Frequency Online UPS' WHEN `power`.`products`.`product_category` = 'line-interactive-ups' THEN 'Line Interactive UPS' WHEN `power`.`products`.`product_category` = 'modular-ups' THEN 'Modular UPS Systems' WHEN `power`.`products`.`product_category` = 'industrial-ups' THEN 'Industrial UPS' WHEN `power`.`products`.`product_category` = 'battery-cabinet' THEN 'Battery Cabinet' WHEN `power`.`products`.`product_category` = 'lead-acid-battery' THEN 'Lead Acid Battery' WHEN `power`.`products`.`product_category` = 'ups-accessories' THEN 'UPS Accessories' ELSE `power`.`products`.`product_category` END AS `category_display_name`, `power`.`products`.`product_description` AS `product_description`, `power`.`products`.`product_features` AS `product_features`, `power`.`products`.`product_image_1` AS `product_image_1`, `power`.`products`.`product_image_2` AS `product_image_2`, `power`.`products`.`specification_image_1` AS `specification_image_1`, `power`.`products`.`specification_image_2` AS `specification_image_2`, `power`.`products`.`display_order` AS `display_order`, `power`.`products`.`created_at` AS `created_at`, `power`.`products`.`updated_at` AS `updated_at` FROM `power`.`products` WHERE `power`.`products`.`is_active` = 1 ORDER BY `power`.`products`.`display_order` ASC, `power`.`products`.`created_at` DESC ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `about_hero`
--
ALTER TABLE `about_hero`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `about_story`
--
ALTER TABLE `about_story`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `admin_users`
--
ALTER TABLE `admin_users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_username` (`username`),
  ADD KEY `idx_email` (`email`),
  ADD KEY `idx_active` (`is_active`);

--
-- Indexes for table `certifications`
--
ALTER TABLE `certifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_active` (`is_active`),
  ADD KEY `idx_order` (`display_order`),
  ADD KEY `idx_expiry` (`expiry_date`);

--
-- Indexes for table `certifications_content`
--
ALTER TABLE `certifications_content`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `clients`
--
ALTER TABLE `clients`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_industry` (`client_industry`),
  ADD KEY `idx_featured` (`is_featured`),
  ADD KEY `idx_active` (`is_active`),
  ADD KEY `idx_order` (`display_order`);

--
-- Indexes for table `client_statistics`
--
ALTER TABLE `client_statistics`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `home_about`
--
ALTER TABLE `home_about`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `home_hero`
--
ALTER TABLE `home_hero`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `pdf`
--
ALTER TABLE `pdf`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_product_id` (`product_id`),
  ADD KEY `idx_active` (`is_active`),
  ADD KEY `idx_type` (`pdf_type`),
  ADD KEY `idx_order` (`display_order`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_category` (`product_category`),
  ADD KEY `idx_active` (`is_active`),
  ADD KEY `idx_order` (`display_order`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `about_hero`
--
ALTER TABLE `about_hero`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `about_story`
--
ALTER TABLE `about_story`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `admin_users`
--
ALTER TABLE `admin_users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `certifications`
--
ALTER TABLE `certifications`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `certifications_content`
--
ALTER TABLE `certifications_content`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `clients`
--
ALTER TABLE `clients`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=100;

--
-- AUTO_INCREMENT for table `client_statistics`
--
ALTER TABLE `client_statistics`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `home_about`
--
ALTER TABLE `home_about`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `home_hero`
--
ALTER TABLE `home_hero`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `pdf`
--
ALTER TABLE `pdf`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=33;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `pdf`
--
ALTER TABLE `pdf`
  ADD CONSTRAINT `pdf_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
