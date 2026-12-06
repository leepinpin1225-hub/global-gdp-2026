/* =====================================================================
   SSMS LAB: Global GDP ranking 2026 (IMF World Economic Outlook, Oct 2026)
   ---------------------------------------------------------------------
   THE PROJECT
   191 economies ranked on total GDP, GDP per capita and GDP per capita at PPP, with growth and inflation
   for the 30 largest. Taiwan ranks 22nd on total GDP, 31st per capita and 9th at PPP: the measure matters.
   WHY IT MATTERS FOR THE JOB
   Pulling data from an API, removing what does not belong (the IMF response includes regional aggregates
   such as World and Euro area), and ranking on several measures is everyday data work, and the PPP vs
   market-rate question is a classic test of whether you understand what a number means.
   DATA
   data/gdp_2026_clean.csv from this repository (197 economies, 6 without 2026 GDP). Loaded below.
   HOW TO USE
   Run PART A, try PART B, compare with PART C, practise PART D out loud.
   ===================================================================== */
IF DB_ID('PortfolioLab') IS NULL CREATE DATABASE PortfolioLab;
GO
USE PortfolioLab;
GO
/* =========================== PART A  Set up =========================== */
DROP TABLE IF EXISTS dbo.gdp_2026;
CREATE TABLE dbo.gdp_2026 (
    country_code CHAR(3) PRIMARY KEY, country NVARCHAR(80) NOT NULL,
    gdp_usd_bn DECIMAL(12,3) NULL, gdp_per_capita_usd DECIMAL(14,3) NULL, gdp_per_capita_ppp DECIMAL(14,3) NULL,
    inflation_pct DECIMAL(8,2) NULL, real_growth_pct DECIMAL(8,2) NULL, population_mn DECIMAL(12,3) NULL
);
INSERT INTO dbo.gdp_2026 VALUES
('ABW', N'Aruba', 4.679, 42933.892, 59259.958, 1.8, 3.7, 0.109),
('AFG', N'Afghanistan', NULL, NULL, NULL, NULL, NULL, NULL),
('AGO', N'Angola', 157.297, 3875.822, 10712.625, 10.6, 4.4, 40.584),
('ALB', N'Albania', 32.769, 13968.053, 28819.181, 3.2, 3.5, 2.346),
('AND', N'Andorra', 4.916, 53987.939, 76287.977, 4.0, 1.9, 0.091),
('ARE', N'UAE', 661.018, 57108.985, 83703.526, 4.5, -3.9, 11.575),
('ARG', N'Argentina', 768.206, 16021.491, 32899.046, 32.5, 2.1, 47.948),
('ARM', N'Armenia', 32.974, 10662.488, 26916.282, 4.6, 5.5, 3.093),
('ATG', N'Antigua and Barbuda', 2.391, 22503.845, 32998.515, 3.6, 2.4, 0.106),
('AUS', N'Australia', 2110.657, 75172.489, 75038.947, 3.9, 1.9, 28.078),
('AUT', N'Austria', 616.896, 67020.079, 78827.86, 3.1, 0.6, 9.205),
('AZE', N'Azerbaijan', 89.181, 8496.633, 26785.527, 5.8, 1.7, 10.496),
('BDI', N'Burundi', 7.606, 510.371, 1036.199, 10.5, 3.6, 14.903),
('BEL', N'Belgium', 772.699, 64773.593, 78906.222, 3.8, 0.7, 11.929),
('BEN', N'Benin', 27.41, 1799.49, 5180.623, 0.8, 7.0, 15.232),
('BFA', N'Burkina Faso', 32.408, 1315.949, 3241.216, 2.1, 4.4, 24.627),
('BGD', N'Bangladesh', 506.357, 2886.485, 10884.317, 8.7, 3.6, 175.423),
('BGR', N'Bulgaria', 146.507, 22999.932, 44602.894, 4.9, 2.6, 6.37),
('BHR', N'Bahrain', 46.018, 28147.361, 63736.496, 2.2, -11.3, 1.635),
('BHS', N'Bahamas, The', 18.279, 43858.318, 47248.099, 3.8, 2.5, 0.417),
('BIH', N'Bosnia and Herzegovina', 37.264, 10844.502, 24354.924, 5.0, 2.3, 3.436),
('BLR', N'Belarus', 108.11, 11962.716, 36024.697, 5.1, 1.9, 9.037),
('BLZ', N'Belize', 3.444, 8078.185, 15613.357, 3.5, 1.9, 0.426),
('BOL', N'Bolivia', 53.843, 4223.196, 12735.864, 12.7, -3.0, 12.749),
('BRA', N'Brazil', 2654.761, 12397.191, 24593.508, 4.4, 2.2, 214.142),
('BRB', N'Barbados', 8.256, 28245.322, 26338.728, 2.6, 1.8, 0.292),
('BRN', N'Brunei Darussalam', 18.873, 40612.989, 98028.035, 0.8, 1.9, 0.465),
('BTN', N'Bhutan', 3.909, 4933.256, 20334.715, 5.6, 7.0, 0.792),
('BWA', N'Botswana', 22.125, 8562.664, 22135.475, 7.2, 4.4, 2.584),
('CAF', N'Central African Republic', 5.079, 891.17, 2169.764, 3.5, 2.7, 5.699),
('CAN', N'Canada', 2490.256, 60105.347, 70374.308, 2.8, 1.1, 41.432),
('CHE', N'Switzerland', 1135.739, 124478.239, 106943.501, 0.7, 1.9, 9.124),
('CHL', N'Chile', 402.243, 19961.495, 37008.224, 3.7, 0.6, 20.151),
('CHN', N'China', 21546.403, 15371.258, 31785.615, 1.0, 4.5, 1401.733),
('CIV', N'Côte d''Ivoire', 110.446, 3263.942, 8693.68, 2.2, 6.0, 33.838),
('CMR', N'Cameroon', 64.81, 2114.827, 6034.143, 3.4, 3.2, 30.646),
('COD', N'Congo, Dem. Rep. of the', 122.281, 1111.44, 2138.497, 4.3, 5.2, 110.02),
('COG', N'Congo, Republic of ', 19.115, 2866.84, 6820.258, 4.0, 3.5, 6.668),
('COL', N'Colombia', 572.735, 10725.535, 23634.179, 6.0, 2.2, 53.399),
('COM', N'Comoros', 1.728, 1858.504, 4193.96, 4.0, 2.9, 0.93),
('CPV', N'Cabo Verde', 3.389, 6555.992, 13466.269, 1.2, 5.0, 0.517),
('CRI', N'Costa Rica', 115.254, 21282.011, 34213.775, -0.8, 3.3, 5.416),
('CYP', N'Cyprus', 44.292, 44477.289, 68255.822, 3.7, 2.9, 0.996),
('CZE', N'Czech Republic', 427.953, 39614.058, 64071.207, 2.1, 1.8, 10.803),
('DEU', N'Germany', 5471.299, 65699.222, 78664.175, 2.7, 1.3, 83.278),
('DJI', N'Djibouti', 4.87, 4556.072, 10061.546, 2.3, 5.6, 1.069),
('DMA', N'Dominica', 0.788, 10428.311, 20692.782, 2.7, 3.1, 0.076),
('DNK', N'Denmark', 499.354, 82713.541, 92876.042, 1.8, 3.7, 6.037),
('DOM', N'Dominican Republic', 145.362, 13245.158, 32597.331, 5.1, 4.6, 10.975),
('DZA', N'Algeria', 331.894, 6910.385, 19718.886, 6.2, 3.8, 48.028),
('ECU', N'Ecuador', 138.199, 7575.095, 17830.789, 2.0, 2.7, 18.244),
('EGY', N'Egypt', 442.886, 4024.115, 23624.161, 13.3, 5.1, 110.058),
('ERI', N'Eritrea', NULL, NULL, NULL, NULL, NULL, NULL),
('ESP', N'Spain', 2085.276, 41755.826, 60105.986, 3.7, 2.5, 49.94),
('EST', N'Estonia', 51.029, 37310.083, 53659.847, 3.0, 2.1, 1.368),
('ETH', N'Ethiopia', 127.145, 1131.489, 4995.553, 11.7, 9.2, 112.37),
('FIN', N'Finland', 338.564, 60156.26, 70254.278, 2.4, 1.7, 5.628),
('FJI', N'Fiji', 6.568, 7033.894, 17139.243, 4.2, 1.9, 0.934),
('FRA', N'France', 3554.155, 51448.379, 68851.584, 2.4, 0.4, 69.082),
('FSM', N'Micronesia, Fed. States of', 0.531, 7010.037, 6481.617, 3.2, 1.4, 0.076),
('GAB', N'Gabon', 25.993, 11033.856, 26223.639, 0.8, 3.0, 2.356),
('GBR', N'United Kingdom', 4268.446, 61108.378, 68476.346, 3.3, 1.3, 69.85),
('GEO', N'Georgia', 44.109, 11234.338, 32661.247, 5.4, 7.2, 3.926),
('GHA', N'Ghana', 128.638, 3603.564, 9241.826, 4.8, 5.7, 35.698),
('GIN', N'Guinea', 45.307, 2797.082, 8010.61, 6.3, 7.2, 16.198),
('GMB', N'Gambia, The', 3.018, 1030.254, 3886.68, 7.0, 5.1, 2.93),
('GNB', N'Guinea-Bissau', 2.944, 1428.983, 3513.308, 2.5, 4.7, 2.06),
('GNQ', N'Equatorial Guinea', 14.28, 8483.513, 18880.278, 3.3, -1.7, 1.683),
('GRC', N'Greece', 304.627, 29413.348, 47365.117, 4.2, 1.8, 10.357),
('GRD', N'Grenada', 1.554, 13297.572, 23277.563, 1.7, 3.9, 0.117),
('GTM', N'Guatemala', 132.27, 6980.149, 16101.681, 3.0, 4.0, 18.95),
('GUY', N'Guyana', 40.341, 38572.443, 98911.849, 4.1, 22.3, 1.046),
('HKG', N'Hong Kong', 455.156, 60321.859, 85843.332, 1.9, 3.8, 7.545),
('HND', N'Honduras', 40.969, 3662.939, 8268.943, 5.6, 3.3, 11.185),
('HRV', N'Croatia', 115.915, 29860.403, 54511.974, 4.5, 2.2, 3.882),
('HTI', N'Haiti', 39.389, 3095.368, 3005.936, 21.5, -1.7, 12.725),
('HUN', N'Hungary', 265.911, 27884.023, 51027.886, 1.9, 1.9, 9.536),
('IDN', N'Indonesia', 1479.954, 5153.073, 19091.481, 3.3, 5.1, 287.198),
('IND', N'India', 4060.207, 2749.652, 12997.619, 5.0, 7.0, 1476.626),
('IRL', N'Ireland', 709.972, 127837.362, 149642.081, 3.4, -1.0, 5.554),
('IRN', N'Iran', 311.95, 3547.548, 20159.085, 78.6, -7.6, 87.934),
('IRQ', N'Iraq', 245.234, 5258.031, 13006.796, 3.5, -16.0, 46.64),
('ISL', N'Iceland', 42.772, 107464.454, 83002.479, 5.6, 1.4, 0.398),
('ISR', N'Israel', 746.982, 72440.768, 60099.573, 1.8, 4.5, 10.312),
('ITA', N'Italy', 2701.737, 45886.416, 66220.626, 3.3, 0.8, 58.879),
('JAM', N'Jamaica', 23.906, 8674.214, 14147.836, 5.9, 0.0, 2.756),
('JOR', N'Jordan', 64.88, 5598.189, 13328.106, 2.5, 2.7, 11.59),
('JPN', N'Japan', 4341.986, 35399.602, 59711.992, 2.0, 0.7, 122.656),
('KAZ', N'Kazakhstan', 397.921, 19311.188, 48351.164, 10.3, 4.4, 20.606),
('KEN', N'Kenya', 151.151, 2785.219, 8036.416, 6.0, 4.5, 54.269),
('KGZ', N'Kyrgyz Republic', 26.687, 3620.227, 10341.868, 12.7, 9.0, 7.372),
('KHM', N'Cambodia', 54.18, 3001.433, 8869.836, 5.6, 3.0, 18.051),
('KIR', N'Kiribati', 0.402, 3057.611, 3933.181, 4.5, 3.0, 0.131),
('KNA', N'Saint Kitts and Nevis', 1.147, 22237.082, 35191.901, 3.6, 1.8, 0.052),
('KOR', N'South Korea', 2245.847, 43511.885, 70250.966, 2.7, 3.3, 51.615),
('KWT', N'Kuwait', 146.911, 28928.251, 46552.426, 2.2, -16.7, 5.078),
('LAO', N'Lao P.D.R.', 18.388, 2330.919, 12053.77, 9.2, 4.5, 7.889),
('LBN', N'Lebanon', NULL, NULL, NULL, NULL, NULL, NULL),
('LBR', N'Liberia', 5.715, 976.261, 2113.277, 5.9, 5.5, 5.854),
('LBY', N'Libya', 56.948, 7557.331, 18223.637, 14.1, 3.3, 7.535),
('LCA', N'Saint Lucia', 2.757, 15091.392, 29573.459, 2.9, 1.2, 0.183),
('LIE', N'Liechtenstein', 9.592, 230417.113, 198987.149, 0.7, 1.0, 0.042),
('LKA', N'Sri Lanka', 110.68, 5062.04, 18246.367, 5.3, 4.0, 21.865),
('LSO', N'Lesotho', 3.102, 1298.243, 3325.014, 4.6, 1.1, 2.39),
('LTU', N'Lithuania', 104.721, 36135.378, 61228.984, 5.4, 2.7, 2.898),
('LUX', N'Luxembourg', 108.33, 155732.853, 156637.972, 3.0, 1.1, 0.696),
('LVA', N'Latvia', 53.162, 28630.35, 46063.33, 3.6, 2.3, 1.857),
('MAC', N'Macao SAR', 54.656, 77049.245, 141442.05, 1.8, 3.3, 0.709),
('MAR', N'Morocco', 195.632, 5141.437, 12425.472, 0.9, 4.5, 38.05),
('MDA', N'Moldova', 22.223, 9496.702, 21182.078, 7.4, 1.5, 2.34),
('MDG', N'Madagascar', 20.975, 649.011, 2124.412, 8.4, 3.8, 32.319),
('MDV', N'Maldives', 8.148, 19506.978, 37791.04, 4.0, 1.0, 0.418),
('MEX', N'Mexico', 2176.236, 16191.354, 26742.583, 3.8, 1.5, 134.407),
('MHL', N'Marshall Islands', 0.338, 9084.688, 7962.011, 8.6, 3.0, 0.037),
('MKD', N'North Macedonia ', 21.236, 11762.444, 32009.023, 4.0, 3.5, 1.805),
('MLI', N'Mali', 34.909, 1342.651, 3684.314, 3.0, 5.5, 26.0),
('MLT', N'Malta', 30.508, 52148.612, 80020.385, 2.4, 4.2, 0.585),
('MMR', N'Myanmar', 83.172, 1507.145, 5283.313, 20.0, 2.0, 55.185),
('MNE', N'Montenegro', 10.123, 16211.268, 36563.549, 3.5, 3.0, 0.624),
('MNG', N'Mongolia', 31.131, 8570.132, 22427.98, 11.0, 6.2, 3.633),
('MOZ', N'Mozambique', 24.769, 672.598, 1721.074, 5.6, 1.0, 36.826),
('MRT', N'Mauritania', 14.264, 3014.577, 9226.987, 8.0, 4.4, 4.732),
('MUS', N'Mauritius', 16.944, 13670.694, 35434.446, 4.7, 2.7, 1.239),
('MWI', N'Malawi', 18.309, 739.756, 1818.776, 21.9, 2.6, 24.75),
('MYS', N'Malaysia', 547.1, 15981.339, 47453.154, 2.2, 5.2, 34.234),
('NAM', N'Namibia', 17.938, 5741.93, 12513.044, 4.1, 2.0, 3.124),
('NER', N'Niger', 23.367, 773.659, 2210.539, -1.9, 7.0, 30.204),
('NGA', N'Nigeria', 386.671, 1594.008, 10051.135, 15.6, 4.2, 242.578),
('NIC', N'Nicaragua', 25.404, 3731.831, 10256.234, 3.5, 3.8, 6.808),
('NLD', N'Netherlands', 1423.856, 78535.007, 88202.268, 2.9, 1.5, 18.13),
('NOR', N'Norway', 651.712, 115188.419, 116168.659, 3.2, 1.5, 5.658),
('NPL', N'Nepal', 45.593, 1540.068, 6614.984, 3.1, 3.6, 29.604),
('NRU', N'Naoero', 0.196, 16076.223, 12373.536, 5.7, 2.1, 0.012),
('NZL', N'New Zealand', 273.395, 51042.936, 58563.226, 4.1, 2.0, 5.356),
('OMN', N'Oman', 121.397, 22424.56, 46196.287, 3.2, 4.1, 5.414),
('PAK', N'Pakistan', 450.134, 1836.401, 7371.413, 7.1, 3.6, 245.117),
('PAN', N'Panama', 96.471, 20876.793, 47129.056, 1.8, 5.0, 4.621),
('PER', N'Peru', 399.593, 11498.075, 20237.84, 3.8, 3.0, 34.753),
('PHL', N'Philippines', 501.692, 4359.848, 13642.362, 5.6, 3.4, 115.071),
('PLW', N'Palau', 0.373, 21308.088, 20860.312, 1.7, 4.3, 0.017),
('PNG', N'Papua New Guinea', 36.296, 3418.49, 4922.847, 4.8, 3.1, 10.618),
('POL', N'Poland', 1133.088, 31186.4, 60051.318, 3.2, 3.4, 36.333),
('PRI', N'Puerto Rico', 133.222, 41850.653, 53917.476, 3.1, -0.1, 3.183),
('PRT', N'Portugal', 375.197, 34815.22, 52980.017, 3.2, 2.1, 10.777),
('PRY', N'Paraguay', 64.001, 9907.04, 23661.966, 3.1, 4.5, 6.46),
('QAT', N'Qatar', 203.044, 63634.301, 103803.683, 3.6, -15.6, 3.191),
('ROU', N'Romania', 470.091, 24741.485, 49627.567, 8.2, -0.5, 19.0),
('RUS', N'Russia', 2861.156, 19953.043, 52602.433, 6.1, 0.9, 143.394),
('RWA', N'Rwanda', 18.673, 1290.355, 4652.331, 12.3, 7.4, 14.471),
('SAU', N'Saudi Arabia', 1343.346, 36577.107, 74294.88, 1.9, -3.3, 36.726),
('SDN', N'Sudan', 30.861, 596.597, 2575.679, 41.3, 7.0, 51.729),
('SEN', N'Senegal', NULL, NULL, NULL, NULL, NULL, NULL),
('SGP', N'Singapore', 667.889, 109116.828, 176927.023, 2.3, 5.0, 6.121),
('SLB', N'Solomon Islands', 1.866, 2294.89, 2728.339, 5.1, 2.7, 0.813),
('SLE', N'Sierra Leone', 8.52, 946.474, 3932.556, 13.8, 4.0, 9.002),
('SLV', N'El Salvador', 39.379, 6124.438, 15076.669, 2.7, 4.5, 6.43),
('SMR', N'San Marino', 2.434, 70662.339, 87523.652, 2.8, 1.3, 0.034),
('SOM', N'Somalia', 14.82, 849.888, 1976.421, 6.3, 2.3, 17.438),
('SRB', N'Serbia', 111.204, 17125.67, 35185.82, 3.1, 3.3, 6.493),
('SSD', N'South Sudan, Republic of', 7.983, 641.948, 1581.996, 27.6, 10.5, 12.436),
('STP', N'São Tomé and Príncipe', 1.123, 4582.34, 6500.763, 11.0, 0.4, 0.245),
('SUR', N'Suriname', 5.981, 8965.309, 23697.206, 10.5, 4.0, 0.667),
('SVK', N'Slovak Republic', 167.062, 30883.575, 49761.338, 3.6, 0.8, 5.409),
('SVN', N'Slovenia', 88.869, 41631.381, 62255.042, 3.5, 3.2, 2.135),
('SWE', N'Sweden', 745.081, 69244.46, 78475.713, 1.1, 2.5, 10.76),
('SWZ', N'Eswatini', 6.054, 4775.377, 13394.358, 2.9, 3.7, 1.268),
('SYC', N'Seychelles', 2.366, 19157.379, 37183.421, 0.9, 1.0, 0.124),
('SYR', N'Syria', NULL, NULL, NULL, NULL, NULL, NULL),
('TCD', N'Chad', 25.237, 1294.821, 3432.57, -0.7, 4.5, 19.491),
('TGO', N'Togo', 13.141, 1480.269, 4275.491, 1.1, 5.0, 8.878),
('THA', N'Thailand', 599.115, 8372.257, 27724.338, 2.1, 2.1, 71.56),
('TJK', N'Tajikistan', 21.114, 2005.012, 6726.729, 4.1, 7.3, 10.53),
('TKM', N'Turkmenistan', 83.0, 12290.818, 24401.028, 5.6, 2.4, 6.753),
('TLS', N'Timor-Leste', 2.17, 1519.903, 5287.853, 2.1, 4.0, 1.427),
('TON', N'Tonga', 0.727, 7342.603, 8635.313, 3.8, 1.8, 0.099),
('TTO', N'Trinidad and Tobago', 26.818, 18603.424, 36688.486, 0.8, 0.2, 1.442),
('TUN', N'Tunisia', 62.738, 5053.369, 16021.717, 5.5, 2.4, 12.415),
('TUR', N'Türkiye', 1817.987, 21079.323, 46678.688, 31.2, 2.7, 86.245),
('TUV', N'Tuvalu', 0.083, 8366.927, 7139.628, 4.3, 3.4, 0.01),
('TWN', N'Taiwan', 1019.596, 43950.969, 103743.323, 2.0, 10.7, 23.198),
('TZA', N'Tanzania', 96.181, 1325.47, 4447.025, 4.0, 6.0, 72.564),
('UGA', N'Uganda', 72.242, 1453.376, 4157.965, 4.2, 6.2, 49.706),
('UKR', N'Ukraine', 229.406, 7075.321, 22228.517, 8.9, 1.0, 32.423),
('URY', N'Uruguay', 95.155, 27338.809, 39008.481, 4.0, 1.3, 3.481),
('USA', N'United States', 32642.373, 95212.135, 95212.135, 3.6, 2.3, 342.838),
('UVK', N'Kosovo', 14.154, 8901.907, 21639.784, 6.8, 3.5, 1.59),
('UZB', N'Uzbekistan', 178.167, 4575.069, 14420.62, 6.9, 7.8, 38.943),
('VCT', N'Saint Vincent and the Grenadines', 1.27, 11404.487, 21737.431, 2.7, 2.3, 0.111),
('VEN', N'Venezuela', 124.184, 4354.739, 9901.716, 467.9, 5.0, 28.517),
('VNM', N'Vietnam', 542.13, 5259.446, 19974.343, 4.7, 8.4, 103.077),
('VUT', N'Vanuatu', 1.386, 4051.693, 4140.714, 2.8, 3.5, 0.342),
('WBG', N'West Bank and Gaza', NULL, NULL, NULL, NULL, NULL, NULL),
('WSM', N'Samoa', 1.347, 6302.886, 8672.079, 1.4, 0.4, 0.214),
('YEM', N'Yemen', 10.982, 566.842, 1570.752, 5.0, -1.5, 19.375),
('ZAF', N'South Africa', 489.083, 7658.897, 16840.972, 4.4, 1.0, 63.858),
('ZMB', N'Zambia', 42.384, 1881.906, 4650.267, 8.0, 5.6, 22.522),
('ZWE', N'Zimbabwe', 65.916, 3718.098, 8498.968, 4.0, 5.0, 17.728);
GO
SELECT COUNT(*) AS economies, COUNT(gdp_usd_bn) AS with_gdp FROM dbo.gdp_2026;   -- 197 and 191

/* =========================== PART B  Questions =========================== */
-- Q1  Top 10 by total GDP and their share of world (all 191) GDP.
-- Q2  Rank every economy on total GDP, per capita and PPP per capita (RANK). Where is Taiwan (TWN) on each?
-- Q3  Price level ratio = GDP per capita / PPP per capita. Which 10 economies are cheapest? Why does this move the PPP ranking?
-- Q4  Among the 30 largest economies: real growth vs inflation; median of each (PERCENTILE_CONT).
-- Q5  Which economies have no 2026 figures? How should a dashboard show them?

/* =========================== PART C  Answers =========================== */
-- A1
WITH t AS (SELECT country, gdp_usd_bn, RANK() OVER (ORDER BY gdp_usd_bn DESC) AS rk FROM dbo.gdp_2026 WHERE gdp_usd_bn IS NOT NULL)
SELECT country, gdp_usd_bn, rk,
       CAST(100.0 * SUM(gdp_usd_bn) OVER (ORDER BY rk ROWS UNBOUNDED PRECEDING) / (SELECT SUM(gdp_usd_bn) FROM dbo.gdp_2026) AS DECIMAL(5,1)) AS cumulative_share_pct
FROM t WHERE rk <= 10 ORDER BY rk;
-- A2
WITH r AS (
  SELECT country_code, country,
         RANK() OVER (ORDER BY gdp_usd_bn DESC)          AS rank_gdp,
         RANK() OVER (ORDER BY gdp_per_capita_usd DESC)  AS rank_per_capita,
         RANK() OVER (ORDER BY gdp_per_capita_ppp DESC)  AS rank_ppp
  FROM dbo.gdp_2026 WHERE gdp_usd_bn IS NOT NULL)
SELECT * FROM r WHERE country_code IN ('TWN', 'JPN', 'KOR', 'GBR', 'USA') ORDER BY rank_gdp;
-- A3  Where prices are low, the same income buys more, so PPP lifts the ranking.
SELECT TOP 10 country, CAST(gdp_per_capita_usd / gdp_per_capita_ppp AS DECIMAL(5,2)) AS price_level_ratio
FROM dbo.gdp_2026 WHERE gdp_per_capita_ppp > 0 ORDER BY price_level_ratio;
-- A4
WITH big AS (SELECT TOP 30 * FROM dbo.gdp_2026 WHERE gdp_usd_bn IS NOT NULL ORDER BY gdp_usd_bn DESC)
SELECT DISTINCT
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY real_growth_pct) OVER () AS median_growth,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY inflation_pct)   OVER () AS median_inflation
FROM big;
-- A5  Show them as 'no data' rather than zero, so they are not ranked last by mistake.
SELECT country_code, country FROM dbo.gdp_2026 WHERE gdp_usd_bn IS NULL;

/* =========================== PART D  Interview practice ===========================
   Q1. Why did you remove regional aggregates from the IMF data?
   Model answer: The API returns 229 entries, and 32 are regions like World or Euro area. Left in, they would take the top of the ranking and double-count countries. I removed them by matching against the IMF's own list of countries, leaving 197 economies.

   Q2. Taiwan is 31st on GDP per capita but 9th at PPP. Which would you use?
   Model answer: For international comparison, trade and market size, market exchange rates (USD 44k, 31st). PPP shows what income buys at home, but Taiwan's price level is about 42% of the US level, and its PPP figure is an IMF estimate, so I treat the 9th place as the most flattering view.

   Q3. What would you do if the API changed its format tomorrow?
   Model answer: Validate the response before using it: expected fields, number of countries, years present, no aggregates in the country list. If a check fails, stop the run and alert, rather than publish a ranking built on a changed schema.

   ================================================================================== */
