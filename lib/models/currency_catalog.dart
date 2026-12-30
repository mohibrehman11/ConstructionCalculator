class CurrencyInfo {
  const CurrencyInfo({
    required this.code,
    required this.symbol,
    required this.name,
    required this.region,
  });

  final String code;
  final String symbol;
  final String name;
  final String region;
}

class CurrencyCatalog {
  static const List<String> popularCodes = [
    'USD', 'GBP', 'EUR', 'PKR', 'INR', 'AED', 'SAR', 'AUD', 'CAD', 'JPY', 'CNY',
  ];

  static const List<CurrencyInfo> all = [
    CurrencyInfo(code: 'USD', symbol: '\$', name: 'US Dollar', region: 'United States'),
    CurrencyInfo(code: 'EUR', symbol: '€', name: 'Euro', region: 'Eurozone / Europe'),
    CurrencyInfo(code: 'GBP', symbol: '£', name: 'British Pound', region: 'United Kingdom'),
    CurrencyInfo(code: 'PKR', symbol: 'Rs', name: 'Pakistani Rupee', region: 'Pakistan'),
    CurrencyInfo(code: 'INR', symbol: '₹', name: 'Indian Rupee', region: 'India'),
    CurrencyInfo(code: 'AED', symbol: 'AED', name: 'UAE Dirham', region: 'United Arab Emirates / Dubai'),
    CurrencyInfo(code: 'SAR', symbol: 'SAR', name: 'Saudi Riyal', region: 'Saudi Arabia'),
    CurrencyInfo(code: 'AUD', symbol: 'A\$', name: 'Australian Dollar', region: 'Australia'),
    CurrencyInfo(code: 'CAD', symbol: 'C\$', name: 'Canadian Dollar', region: 'Canada'),
    CurrencyInfo(code: 'CHF', symbol: 'CHF', name: 'Swiss Franc', region: 'Switzerland'),
    CurrencyInfo(code: 'CNY', symbol: '¥', name: 'Chinese Yuan', region: 'China'),
    CurrencyInfo(code: 'JPY', symbol: '¥', name: 'Japanese Yen', region: 'Japan'),
    CurrencyInfo(code: 'SGD', symbol: 'S\$', name: 'Singapore Dollar', region: 'Singapore'),
    CurrencyInfo(code: 'NZD', symbol: 'NZ\$', name: 'New Zealand Dollar', region: 'New Zealand'),
    CurrencyInfo(code: 'HKD', symbol: 'HK\$', name: 'Hong Kong Dollar', region: 'Hong Kong'),
    CurrencyInfo(code: 'KRW', symbol: '₩', name: 'South Korean Won', region: 'South Korea'),
    CurrencyInfo(code: 'TRY', symbol: '₺', name: 'Turkish Lira', region: 'Turkey'),
    CurrencyInfo(code: 'QAR', symbol: 'QAR', name: 'Qatari Riyal', region: 'Qatar'),
    CurrencyInfo(code: 'KWD', symbol: 'KWD', name: 'Kuwaiti Dinar', region: 'Kuwait'),
    CurrencyInfo(code: 'OMR', symbol: 'OMR', name: 'Omani Rial', region: 'Oman'),
    CurrencyInfo(code: 'BHD', symbol: 'BHD', name: 'Bahraini Dinar', region: 'Bahrain'),
    CurrencyInfo(code: 'JOD', symbol: 'JOD', name: 'Jordanian Dinar', region: 'Jordan'),
    CurrencyInfo(code: 'EGP', symbol: 'E£', name: 'Egyptian Pound', region: 'Egypt'),
    CurrencyInfo(code: 'BDT', symbol: '৳', name: 'Bangladeshi Taka', region: 'Bangladesh'),
    CurrencyInfo(code: 'LKR', symbol: 'LKR', name: 'Sri Lankan Rupee', region: 'Sri Lanka'),
    CurrencyInfo(code: 'NPR', symbol: 'NPR', name: 'Nepalese Rupee', region: 'Nepal'),
    CurrencyInfo(code: 'AFN', symbol: 'AFN', name: 'Afghan Afghani', region: 'Afghanistan'),
    CurrencyInfo(code: 'MYR', symbol: 'RM', name: 'Malaysian Ringgit', region: 'Malaysia'),
    CurrencyInfo(code: 'IDR', symbol: 'Rp', name: 'Indonesian Rupiah', region: 'Indonesia'),
    CurrencyInfo(code: 'PHP', symbol: '₱', name: 'Philippine Peso', region: 'Philippines'),
    CurrencyInfo(code: 'THB', symbol: '฿', name: 'Thai Baht', region: 'Thailand'),
    CurrencyInfo(code: 'VND', symbol: '₫', name: 'Vietnamese Dong', region: 'Vietnam'),
    CurrencyInfo(code: 'TWD', symbol: 'NT\$', name: 'New Taiwan Dollar', region: 'Taiwan'),
    CurrencyInfo(code: 'BRL', symbol: 'R\$', name: 'Brazilian Real', region: 'Brazil'),
    CurrencyInfo(code: 'MXN', symbol: 'MX\$', name: 'Mexican Peso', region: 'Mexico'),
    CurrencyInfo(code: 'ARS', symbol: 'ARS', name: 'Argentine Peso', region: 'Argentina'),
    CurrencyInfo(code: 'CLP', symbol: 'CLP', name: 'Chilean Peso', region: 'Chile'),
    CurrencyInfo(code: 'COP', symbol: 'COP', name: 'Colombian Peso', region: 'Colombia'),
    CurrencyInfo(code: 'PEN', symbol: 'S/', name: 'Peruvian Sol', region: 'Peru'),
    CurrencyInfo(code: 'UYU', symbol: 'UYU', name: 'Uruguayan Peso', region: 'Uruguay'),
    CurrencyInfo(code: 'ZAR', symbol: 'R', name: 'South African Rand', region: 'South Africa'),
    CurrencyInfo(code: 'NGN', symbol: '₦', name: 'Nigerian Naira', region: 'Nigeria'),
    CurrencyInfo(code: 'KES', symbol: 'KSh', name: 'Kenyan Shilling', region: 'Kenya'),
    CurrencyInfo(code: 'GHS', symbol: 'GH₵', name: 'Ghanaian Cedi', region: 'Ghana'),
    CurrencyInfo(code: 'TZS', symbol: 'TSh', name: 'Tanzanian Shilling', region: 'Tanzania'),
    CurrencyInfo(code: 'UGX', symbol: 'USh', name: 'Ugandan Shilling', region: 'Uganda'),
    CurrencyInfo(code: 'ETB', symbol: 'ETB', name: 'Ethiopian Birr', region: 'Ethiopia'),
    CurrencyInfo(code: 'MAD', symbol: 'MAD', name: 'Moroccan Dirham', region: 'Morocco'),
    CurrencyInfo(code: 'DZD', symbol: 'DZD', name: 'Algerian Dinar', region: 'Algeria'),
    CurrencyInfo(code: 'TND', symbol: 'TND', name: 'Tunisian Dinar', region: 'Tunisia'),
    CurrencyInfo(code: 'LYD', symbol: 'LYD', name: 'Libyan Dinar', region: 'Libya'),
    CurrencyInfo(code: 'IQD', symbol: 'IQD', name: 'Iraqi Dinar', region: 'Iraq'),
    CurrencyInfo(code: 'LBP', symbol: 'LBP', name: 'Lebanese Pound', region: 'Lebanon'),
    CurrencyInfo(code: 'IRR', symbol: 'IRR', name: 'Iranian Rial', region: 'Iran'),
    CurrencyInfo(code: 'ILS', symbol: '₪', name: 'Israeli New Shekel', region: 'Israel'),
    CurrencyInfo(code: 'PLN', symbol: 'zł', name: 'Polish Zloty', region: 'Poland'),
    CurrencyInfo(code: 'SEK', symbol: 'kr', name: 'Swedish Krona', region: 'Sweden'),
    CurrencyInfo(code: 'NOK', symbol: 'kr', name: 'Norwegian Krone', region: 'Norway'),
    CurrencyInfo(code: 'DKK', symbol: 'kr', name: 'Danish Krone', region: 'Denmark'),
    CurrencyInfo(code: 'CZK', symbol: 'Kč', name: 'Czech Koruna', region: 'Czech Republic'),
    CurrencyInfo(code: 'HUF', symbol: 'Ft', name: 'Hungarian Forint', region: 'Hungary'),
    CurrencyInfo(code: 'RON', symbol: 'lei', name: 'Romanian Leu', region: 'Romania'),
    CurrencyInfo(code: 'BGN', symbol: 'лв', name: 'Bulgarian Lev', region: 'Bulgaria'),
    CurrencyInfo(code: 'RSD', symbol: 'RSD', name: 'Serbian Dinar', region: 'Serbia'),
    CurrencyInfo(code: 'BAM', symbol: 'KM', name: 'Bosnia-Herzegovina Mark', region: 'Bosnia and Herzegovina'),
    CurrencyInfo(code: 'ALL', symbol: 'L', name: 'Albanian Lek', region: 'Albania'),
    CurrencyInfo(code: 'MKD', symbol: 'MKD', name: 'Macedonian Denar', region: 'North Macedonia'),
    CurrencyInfo(code: 'ISK', symbol: 'kr', name: 'Icelandic Króna', region: 'Iceland'),
    CurrencyInfo(code: 'UAH', symbol: '₴', name: 'Ukrainian Hryvnia', region: 'Ukraine'),
    CurrencyInfo(code: 'RUB', symbol: '₽', name: 'Russian Ruble', region: 'Russia'),
    CurrencyInfo(code: 'BYN', symbol: 'BYN', name: 'Belarusian Ruble', region: 'Belarus'),
    CurrencyInfo(code: 'GEL', symbol: '₾', name: 'Georgian Lari', region: 'Georgia'),
    CurrencyInfo(code: 'AMD', symbol: '֏', name: 'Armenian Dram', region: 'Armenia'),
    CurrencyInfo(code: 'AZN', symbol: '₼', name: 'Azerbaijani Manat', region: 'Azerbaijan'),
    CurrencyInfo(code: 'KZT', symbol: '₸', name: 'Kazakhstani Tenge', region: 'Kazakhstan'),
    CurrencyInfo(code: 'UZS', symbol: 'UZS', name: 'Uzbekistani Som', region: 'Uzbekistan'),
    CurrencyInfo(code: 'KGS', symbol: 'KGS', name: 'Kyrgyzstani Som', region: 'Kyrgyzstan'),
    CurrencyInfo(code: 'TJS', symbol: 'TJS', name: 'Tajikistani Somoni', region: 'Tajikistan'),
    CurrencyInfo(code: 'TMT', symbol: 'TMT', name: 'Turkmenistan Manat', region: 'Turkmenistan'),
    CurrencyInfo(code: 'MNT', symbol: '₮', name: 'Mongolian Tugrik', region: 'Mongolia'),
    CurrencyInfo(code: 'MMK', symbol: 'MMK', name: 'Myanmar Kyat', region: 'Myanmar'),
    CurrencyInfo(code: 'KHR', symbol: '៛', name: 'Cambodian Riel', region: 'Cambodia'),
    CurrencyInfo(code: 'LAK', symbol: '₭', name: 'Lao Kip', region: 'Laos'),
    CurrencyInfo(code: 'BND', symbol: 'B\$', name: 'Brunei Dollar', region: 'Brunei'),
    CurrencyInfo(code: 'MVR', symbol: 'MVR', name: 'Maldivian Rufiyaa', region: 'Maldives'),
    CurrencyInfo(code: 'BTN', symbol: 'Nu', name: 'Bhutanese Ngultrum', region: 'Bhutan'),
    CurrencyInfo(code: 'MOP', symbol: 'MOP', name: 'Macanese Pataca', region: 'Macau'),
    CurrencyInfo(code: 'FJD', symbol: 'FJ\$', name: 'Fijian Dollar', region: 'Fiji'),
    CurrencyInfo(code: 'PGK', symbol: 'K', name: 'Papua New Guinean Kina', region: 'Papua New Guinea'),
    CurrencyInfo(code: 'WST', symbol: 'WS\$', name: 'Samoan Tala', region: 'Samoa'),
    CurrencyInfo(code: 'TOP', symbol: 'T\$', name: 'Tongan Paʻanga', region: 'Tonga'),
    CurrencyInfo(code: 'SBD', symbol: 'SI\$', name: 'Solomon Islands Dollar', region: 'Solomon Islands'),
    CurrencyInfo(code: 'VUV', symbol: 'VT', name: 'Vanuatu Vatu', region: 'Vanuatu'),
    CurrencyInfo(code: 'XPF', symbol: 'XPF', name: 'CFP Franc', region: 'French Polynesia / New Caledonia'),
    CurrencyInfo(code: 'XOF', symbol: 'CFA', name: 'West African CFA Franc', region: 'West Africa'),
    CurrencyInfo(code: 'XAF', symbol: 'FCFA', name: 'Central African CFA Franc', region: 'Central Africa'),
    CurrencyInfo(code: 'XCD', symbol: 'EC\$', name: 'East Caribbean Dollar', region: 'East Caribbean'),
    CurrencyInfo(code: 'JMD', symbol: 'J\$', name: 'Jamaican Dollar', region: 'Jamaica'),
    CurrencyInfo(code: 'TTD', symbol: 'TT\$', name: 'Trinidad & Tobago Dollar', region: 'Trinidad and Tobago'),
    CurrencyInfo(code: 'BBD', symbol: 'Bds\$', name: 'Barbadian Dollar', region: 'Barbados'),
    CurrencyInfo(code: 'BSD', symbol: 'B\$', name: 'Bahamian Dollar', region: 'Bahamas'),
    CurrencyInfo(code: 'BZD', symbol: 'BZ\$', name: 'Belize Dollar', region: 'Belize'),
    CurrencyInfo(code: 'BMD', symbol: 'BD\$', name: 'Bermudian Dollar', region: 'Bermuda'),
    CurrencyInfo(code: 'KYD', symbol: 'CI\$', name: 'Cayman Islands Dollar', region: 'Cayman Islands'),
    CurrencyInfo(code: 'DOP', symbol: 'RD\$', name: 'Dominican Peso', region: 'Dominican Republic'),
    CurrencyInfo(code: 'CUP', symbol: 'CUP', name: 'Cuban Peso', region: 'Cuba'),
    CurrencyInfo(code: 'HTG', symbol: 'HTG', name: 'Haitian Gourde', region: 'Haiti'),
    CurrencyInfo(code: 'GTQ', symbol: 'Q', name: 'Guatemalan Quetzal', region: 'Guatemala'),
    CurrencyInfo(code: 'HNL', symbol: 'L', name: 'Honduran Lempira', region: 'Honduras'),
    CurrencyInfo(code: 'NIO', symbol: 'C\$', name: 'Nicaraguan Córdoba', region: 'Nicaragua'),
    CurrencyInfo(code: 'CRC', symbol: '₡', name: 'Costa Rican Colón', region: 'Costa Rica'),
    CurrencyInfo(code: 'PAB', symbol: 'B/.', name: 'Panamanian Balboa', region: 'Panama'),
    CurrencyInfo(code: 'BOB', symbol: 'Bs', name: 'Bolivian Boliviano', region: 'Bolivia'),
    CurrencyInfo(code: 'PYG', symbol: '₲', name: 'Paraguayan Guaraní', region: 'Paraguay'),
    CurrencyInfo(code: 'VES', symbol: 'Bs.S', name: 'Venezuelan Bolívar', region: 'Venezuela'),
    CurrencyInfo(code: 'GYD', symbol: 'G\$', name: 'Guyanese Dollar', region: 'Guyana'),
    CurrencyInfo(code: 'SRD', symbol: 'SR\$', name: 'Surinamese Dollar', region: 'Suriname'),
    CurrencyInfo(code: 'AWG', symbol: 'Afl', name: 'Aruban Florin', region: 'Aruba'),
    CurrencyInfo(code: 'ANG', symbol: 'NAf', name: 'Netherlands Antillean Guilder', region: 'Curaçao / Sint Maarten'),
    CurrencyInfo(code: 'AOA', symbol: 'Kz', name: 'Angolan Kwanza', region: 'Angola'),
    CurrencyInfo(code: 'BWP', symbol: 'P', name: 'Botswana Pula', region: 'Botswana'),
    CurrencyInfo(code: 'NAD', symbol: 'N\$', name: 'Namibian Dollar', region: 'Namibia'),
    CurrencyInfo(code: 'MZN', symbol: 'MT', name: 'Mozambican Metical', region: 'Mozambique'),
    CurrencyInfo(code: 'ZMW', symbol: 'ZK', name: 'Zambian Kwacha', region: 'Zambia'),
    CurrencyInfo(code: 'MWK', symbol: 'MK', name: 'Malawian Kwacha', region: 'Malawi'),
    CurrencyInfo(code: 'MUR', symbol: 'Rs', name: 'Mauritian Rupee', region: 'Mauritius'),
    CurrencyInfo(code: 'SCR', symbol: 'SCR', name: 'Seychellois Rupee', region: 'Seychelles'),
    CurrencyInfo(code: 'RWF', symbol: 'RF', name: 'Rwandan Franc', region: 'Rwanda'),
    CurrencyInfo(code: 'BIF', symbol: 'BIF', name: 'Burundian Franc', region: 'Burundi'),
    CurrencyInfo(code: 'CDF', symbol: 'CDF', name: 'Congolese Franc', region: 'DR Congo'),
    CurrencyInfo(code: 'MGA', symbol: 'Ar', name: 'Malagasy Ariary', region: 'Madagascar'),
    CurrencyInfo(code: 'SOS', symbol: 'SOS', name: 'Somali Shilling', region: 'Somalia'),
    CurrencyInfo(code: 'DJF', symbol: 'DJF', name: 'Djiboutian Franc', region: 'Djibouti'),
    CurrencyInfo(code: 'SDG', symbol: 'SDG', name: 'Sudanese Pound', region: 'Sudan'),
    CurrencyInfo(code: 'SSP', symbol: 'SSP', name: 'South Sudanese Pound', region: 'South Sudan'),
    CurrencyInfo(code: 'ERN', symbol: 'ERN', name: 'Eritrean Nakfa', region: 'Eritrea'),
    CurrencyInfo(code: 'GMD', symbol: 'D', name: 'Gambian Dalasi', region: 'Gambia'),
    CurrencyInfo(code: 'GNF', symbol: 'GNF', name: 'Guinean Franc', region: 'Guinea'),
    CurrencyInfo(code: 'LRD', symbol: 'L\$', name: 'Liberian Dollar', region: 'Liberia'),
    CurrencyInfo(code: 'SLE', symbol: 'Le', name: 'Sierra Leonean Leone', region: 'Sierra Leone'),
    CurrencyInfo(code: 'CVE', symbol: 'CVE', name: 'Cape Verdean Escudo', region: 'Cape Verde'),
    CurrencyInfo(code: 'MRU', symbol: 'MRU', name: 'Mauritanian Ouguiya', region: 'Mauritania'),
    CurrencyInfo(code: 'KMF', symbol: 'KMF', name: 'Comorian Franc', region: 'Comoros'),
    CurrencyInfo(code: 'LSL', symbol: 'LSL', name: 'Lesotho Loti', region: 'Lesotho'),
    CurrencyInfo(code: 'SZL', symbol: 'SZL', name: 'Swazi Lilangeni', region: 'Eswatini'),
    CurrencyInfo(code: 'SYP', symbol: 'SYP', name: 'Syrian Pound', region: 'Syria'),
    CurrencyInfo(code: 'YER', symbol: 'YER', name: 'Yemeni Rial', region: 'Yemen'),
    CurrencyInfo(code: 'MDL', symbol: 'MDL', name: 'Moldovan Leu', region: 'Moldova'),
    CurrencyInfo(code: 'ZWG', symbol: 'ZWG', name: 'Zimbabwe Gold', region: 'Zimbabwe'),
  ];

  static const Map<String, String> _countryToCode = {
    // North America & Caribbean
    'US': 'USD', 'PR': 'USD', 'VI': 'USD', 'GU': 'USD', 'AS': 'USD', 'EC': 'USD', 'SV': 'USD', 'TL': 'USD',
    'CA': 'CAD', 'MX': 'MXN', 'JM': 'JMD', 'TT': 'TTD', 'BB': 'BBD', 'BS': 'BSD',
    'BZ': 'BZD', 'BM': 'BMD', 'KY': 'KYD', 'DO': 'DOP', 'CU': 'CUP', 'HT': 'HTG',
    'GT': 'GTQ', 'HN': 'HNL', 'NI': 'NIO', 'CR': 'CRC', 'PA': 'PAB', 'AW': 'AWG', 'CW': 'ANG', 'SX': 'ANG',
    'AG': 'XCD', 'DM': 'XCD', 'GD': 'XCD', 'KN': 'XCD', 'LC': 'XCD', 'VC': 'XCD',
    // South America
    'BR': 'BRL', 'AR': 'ARS', 'CL': 'CLP', 'CO': 'COP', 'PE': 'PEN', 'UY': 'UYU',
    'BO': 'BOB', 'PY': 'PYG', 'VE': 'VES', 'GY': 'GYD', 'SR': 'SRD',
    // UK & Europe (Eurozone + non-Euro)
    'GB': 'GBP', 'UK': 'GBP', 'GG': 'GBP', 'JE': 'GBP', 'IM': 'GBP',
    'AT': 'EUR', 'BE': 'EUR', 'HR': 'EUR', 'CY': 'EUR', 'EE': 'EUR', 'FI': 'EUR',
    'FR': 'EUR', 'DE': 'EUR', 'GR': 'EUR', 'IE': 'EUR', 'IT': 'EUR', 'LV': 'EUR',
    'LT': 'EUR', 'LU': 'EUR', 'MT': 'EUR', 'NL': 'EUR', 'PT': 'EUR', 'SK': 'EUR',
    'SI': 'EUR', 'ES': 'EUR', 'AD': 'EUR', 'MC': 'EUR', 'SM': 'EUR', 'VA': 'EUR', 'ME': 'EUR', 'XK': 'EUR',
    'CH': 'CHF', 'LI': 'CHF', 'PL': 'PLN', 'SE': 'SEK', 'NO': 'NOK', 'DK': 'DKK',
    'CZ': 'CZK', 'HU': 'HUF', 'RO': 'RON', 'BG': 'BGN', 'RS': 'RSD', 'BA': 'BAM',
    'AL': 'ALL', 'MK': 'MKD', 'IS': 'ISK', 'UA': 'UAH', 'RU': 'RUB', 'BY': 'BYN',
    'MD': 'MDL', 'TR': 'TRY', 'GE': 'GEL', 'AM': 'AMD', 'AZ': 'AZN',
    // Middle East & South/Central Asia
    'PK': 'PKR', 'IN': 'INR', 'BD': 'BDT', 'LK': 'LKR', 'NP': 'NPR', 'AF': 'AFN',
    'MV': 'MVR', 'BT': 'BTN', 'AE': 'AED', 'SA': 'SAR', 'QA': 'QAR', 'KW': 'KWD',
    'OM': 'OMR', 'BH': 'BHD', 'JO': 'JOD', 'EG': 'EGP', 'IQ': 'IQD', 'LB': 'LBP',
    'IR': 'IRR', 'IL': 'ILS', 'PS': 'ILS', 'SY': 'SYP', 'YE': 'YER',
    'KZ': 'KZT', 'UZ': 'UZS', 'KG': 'KGS', 'TJ': 'TJS', 'TM': 'TMT', 'MN': 'MNT',
    // East / Southeast Asia & Oceania
    'CN': 'CNY', 'JP': 'JPY', 'KR': 'KRW', 'TW': 'TWD', 'HK': 'HKD', 'MO': 'MOP',
    'SG': 'SGD', 'MY': 'MYR', 'ID': 'IDR', 'PH': 'PHP', 'TH': 'THB', 'VN': 'VND',
    'MM': 'MMK', 'KH': 'KHR', 'LA': 'LAK', 'BN': 'BND',
    'AU': 'AUD', 'NZ': 'NZD', 'FJ': 'FJD', 'PG': 'PGK', 'WS': 'WST', 'TO': 'TOP',
    'SB': 'SBD', 'VU': 'VUV', 'PF': 'XPF', 'NC': 'XPF',
    // Africa
    'ZA': 'ZAR', 'NG': 'NGN', 'KE': 'KES', 'GH': 'GHS', 'TZ': 'TZS', 'UG': 'UGX',
    'ET': 'ETB', 'MA': 'MAD', 'DZ': 'DZD', 'TN': 'TND', 'LY': 'LYD', 'AO': 'AOA',
    'BW': 'BWP', 'NA': 'NAD', 'MZ': 'MZN', 'ZM': 'ZMW', 'MW': 'MWK', 'MU': 'MUR',
    'SC': 'SCR', 'RW': 'RWF', 'BI': 'BIF', 'CD': 'CDF', 'MG': 'MGA', 'SO': 'SOS',
    'DJ': 'DJF', 'SD': 'SDG', 'SS': 'SSP', 'ER': 'ERN', 'GM': 'GMD', 'GN': 'GNF',
    'LR': 'LRD', 'SL': 'SLE', 'CV': 'CVE', 'MR': 'MRU', 'KM': 'KMF', 'LS': 'LSL',
    'SZ': 'SZL', 'ZW': 'ZWG',
    'SN': 'XOF', 'CI': 'XOF', 'ML': 'XOF', 'BF': 'XOF', 'NE': 'XOF', 'TG': 'XOF', 'BJ': 'XOF', 'GW': 'XOF',
    'CM': 'XAF', 'GA': 'XAF', 'CG': 'XAF', 'TD': 'XAF', 'CF': 'XAF', 'GQ': 'XAF',
  };

  static const Map<String, String> _timezoneToCountry = {
    'Asia/Karachi': 'PK',
    'Asia/Kolkata': 'IN',
    'Asia/Calcutta': 'IN',
    'Asia/Dhaka': 'BD',
    'Asia/Colombo': 'LK',
    'Asia/Kathmandu': 'NP',
    'Asia/Kabul': 'AF',
    'Asia/Dubai': 'AE',
    'Asia/Riyadh': 'SA',
    'Asia/Qatar': 'QA',
    'Asia/Kuwait': 'KW',
    'Asia/Muscat': 'OM',
    'Asia/Bahrain': 'BH',
    'Asia/Amman': 'JO',
    'Asia/Baghdad': 'IQ',
    'Asia/Beirut': 'LB',
    'Asia/Tehran': 'IR',
    'Asia/Jerusalem': 'IL',
    'Asia/Singapore': 'SG',
    'Asia/Kuala_Lumpur': 'MY',
    'Asia/Jakarta': 'ID',
    'Asia/Manila': 'PH',
    'Asia/Bangkok': 'TH',
    'Asia/Ho_Chi_Minh': 'VN',
    'Asia/Saigon': 'VN',
    'Asia/Tokyo': 'JP',
    'Asia/Seoul': 'KR',
    'Asia/Shanghai': 'CN',
    'Asia/Hong_Kong': 'HK',
    'Asia/Taipei': 'TW',
    'Europe/London': 'GB',
    'Europe/Dublin': 'IE',
    'Europe/Paris': 'FR',
    'Europe/Berlin': 'DE',
    'Europe/Madrid': 'ES',
    'Europe/Rome': 'IT',
    'Europe/Amsterdam': 'NL',
    'Europe/Brussels': 'BE',
    'Europe/Vienna': 'AT',
    'Europe/Lisbon': 'PT',
    'Europe/Athens': 'GR',
    'Europe/Helsinki': 'FI',
    'Europe/Zurich': 'CH',
    'Europe/Warsaw': 'PL',
    'Europe/Stockholm': 'SE',
    'Europe/Oslo': 'NO',
    'Europe/Copenhagen': 'DK',
    'Europe/Prague': 'CZ',
    'Europe/Budapest': 'HU',
    'Europe/Bucharest': 'RO',
    'Europe/Istanbul': 'TR',
    'Europe/Kyiv': 'UA',
    'Europe/Moscow': 'RU',
    'Africa/Cairo': 'EG',
    'Africa/Lagos': 'NG',
    'Africa/Johannesburg': 'ZA',
    'Africa/Nairobi': 'KE',
    'Africa/Accra': 'GH',
    'Africa/Casablanca': 'MA',
    'Africa/Algiers': 'DZ',
    'Africa/Tunis': 'TN',
    'Australia/Sydney': 'AU',
    'Australia/Melbourne': 'AU',
    'Australia/Brisbane': 'AU',
    'Australia/Perth': 'AU',
    'Pacific/Auckland': 'NZ',
    'America/Toronto': 'CA',
    'America/Vancouver': 'CA',
    'America/Montreal': 'CA',
    'America/Mexico_City': 'MX',
    'America/Sao_Paulo': 'BR',
    'America/Argentina/Buenos_Aires': 'AR',
    'America/Santiago': 'CL',
    'America/Bogota': 'CO',
    'America/Lima': 'PE',
    'America/New_York': 'US',
    'America/Chicago': 'US',
    'America/Denver': 'US',
    'America/Los_Angeles': 'US',
  };

  static CurrencyInfo get defaultCurrency => all.first; // USD

  static CurrencyInfo? byCode(String? code) {
    if (code == null || code.trim().isEmpty) return null;
    final upper = code.trim().toUpperCase();
    for (final c in all) {
      if (c.code == upper) return c;
    }
    return null;
  }

  static CurrencyInfo byCodeOrSymbol({String? code, String? symbol}) {
    final fromCode = byCode(code);
    if (fromCode != null) return fromCode;
    if (symbol != null && symbol.trim().isNotEmpty) {
      final s = symbol.trim();
      for (final c in all) {
        if (c.symbol == s) return c;
      }
      return CurrencyInfo(code: s.toUpperCase(), symbol: s, name: s, region: 'Custom');
    }
    return defaultCurrency;
  }

  static CurrencyInfo resolveFromRegion({
    String? countryCode,
    String? currencyCode,
    String? timezone,
  }) {
    // 1. Direct ISO currency code from Android Locale/Currency API
    final direct = byCode(currencyCode);
    if (direct != null) return direct;

    // 2. Country code (SIM / Network / Locale)
    if (countryCode != null && countryCode.trim().isNotEmpty) {
      final mapped = _countryToCode[countryCode.trim().toUpperCase()];
      final found = byCode(mapped);
      if (found != null) return found;
    }

    // 3. Timezone fallback (handles Wi-Fi tablets set to English US)
    if (timezone != null && timezone.trim().isNotEmpty) {
      final tzCountry = _timezoneToCountry[timezone.trim()];
      if (tzCountry != null) {
        final mapped = _countryToCode[tzCountry];
        final found = byCode(mapped);
        if (found != null) return found;
      }
    }

    // 4. Safe fallback
    return defaultCurrency;
  }
}
