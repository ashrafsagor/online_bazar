/// Bangladesh administrative hierarchy (8 Divisions -> 64 Districts -> Upazilas / City Thanas)
/// used for structured delivery address entry during checkout.
class BdLocations {
  BdLocations._();

  static const String defaultDivision = 'Dhaka';
  static const String defaultDistrict = 'Dhaka';
  static const String defaultUpazila = 'Dhanmondi';

  static const Map<String, Map<String, List<String>>> hierarchy = {
    'Dhaka': {
      'Dhaka': [
        'Dhanmondi',
        'Mirpur',
        'Uttara',
        'Mohammadpur',
        'Gulshan',
        'Banani',
        'Badda',
        'Motijheel',
        'Tejgaon',
        'Shahbagh',
        'Rampura',
        'Khilgaon',
        'Jatrabari',
        'Pallabi',
        'Lalbagh',
        'Sutrapur',
        'Wari',
        'Demra',
        'Savar',
        'Keraniganj',
        'Dhamrai',
        'Dohar',
        'Nawabganj',
      ],
      'Gazipur': [
        'Gazipur Sadar',
        'Tongi',
        'Kaliakair',
        'Kaliganj',
        'Kapasia',
        'Sreepur',
      ],
      'Narayanganj': [
        'Narayanganj Sadar',
        'Araihazar',
        'Bandar',
        'Rupganj',
        'Sonargaon',
        'Siddhirganj',
        'Fatullah',
      ],
      'Narsingdi': [
        'Narsingdi Sadar',
        'Belabo',
        'Monohardi',
        'Palash',
        'Raipura',
        'Shibpur',
      ],
      'Tangail': [
        'Tangail Sadar',
        'Basail',
        'Bhuapur',
        'Delduar',
        'Dhanbari',
        'Ghatail',
        'Gopalpur',
        'Kalihati',
        'Madhupur',
        'Mirzapur',
        'Nagarpur',
        'Sakhipur',
      ],
      'Kishoreganj': [
        'Kishoreganj Sadar',
        'Austagram',
        'Bajitpur',
        'Bhairab',
        'Hossainpur',
        'Itna',
        'Karimganj',
        'Katiadi',
        'Kuliarchar',
        'Mithamain',
        'Nikli',
        'Pakundia',
        'Tarail',
      ],
      'Manikganj': [
        'Manikganj Sadar',
        'Daulatpur',
        'Ghior',
        'Harirampur',
        'Saturia',
        'Shivalaya',
        'Singair',
      ],
      'Munshiganj': [
        'Munshiganj Sadar',
        'Gazaria',
        'Lohajang',
        'Sirajdikhan',
        'Sreenagar',
        'Tongibari',
      ],
      'Faridpur': [
        'Faridpur Sadar',
        'Alfadanga',
        'Bhanga',
        'Boalmari',
        'Charbhadrasan',
        'Madhukhali',
        'Nagarkanda',
        'Sadarpur',
        'Saltha',
      ],
      'Gopalganj': [
        'Gopalganj Sadar',
        'Kashiani',
        'Kotalipara',
        'Muksudpur',
        'Tungipara',
      ],
      'Madaripur': [
        'Madaripur Sadar',
        'Dashar',
        'Kalkini',
        'Rajoir',
        'Shibchar',
      ],
      'Rajbari': [
        'Rajbari Sadar',
        'Baliakandi',
        'Goalandaghat',
        'Kalukhali',
        'Pangsha',
      ],
      'Shariatpur': [
        'Shariatpur Sadar',
        'Bhedarganj',
        'Damudya',
        'Gosairhat',
        'Naria',
        'Zajira',
      ],
    },
    'Chattogram': {
      'Chattogram': [
        'Kotwali',
        'Panchlaish',
        'Agrabad',
        'Halishahar',
        'Pahartali',
        'Patenga',
        'Chawkbazar',
        'Anwara',
        'Banshkhali',
        'Boalkhali',
        'Chandanaish',
        'Fatikchhari',
        'Hathazari',
        'Karnaphuli',
        'Lohagara',
        'Mirsharai',
        'Patiya',
        'Rangunia',
        'Raozan',
        'Sandwip',
        'Satkania',
        'Sitakunda',
      ],
      "Cox's Bazar": [
        "Cox's Bazar Sadar",
        'Chakaria',
        'Eidgaon',
        'Kutubdia',
        'Maheshkhali',
        'Pekua',
        'Ramu',
        'Teknaf',
        'Ukhia',
      ],
      'Cumilla': [
        'Cumilla Adarsha Sadar',
        'Cumilla Sadar Dakshin',
        'Barura',
        'Brahmanpara',
        'Burichang',
        'Chandina',
        'Chauddagram',
        'Daudkandi',
        'Debidwar',
        'Homna',
        'Laksam',
        'Lalmai',
        'Meghna',
        'Monohargonj',
        'Muradnagar',
        'Nangalkot',
        'Titas',
      ],
      'Brahmanbaria': [
        'Brahmanbaria Sadar',
        'Akhaura',
        'Ashuganj',
        'Bancharampur',
        'Bijoynagar',
        'Kasba',
        'Nabinagar',
        'Nasirnagar',
        'Sarail',
      ],
      'Chandpur': [
        'Chandpur Sadar',
        'Faridganj',
        'Haimchar',
        'Haziganj',
        'Kachua',
        'Matlab Dakshin',
        'Matlab Uttar',
        'Shahrasti',
      ],
      'Feni': [
        'Feni Sadar',
        'Chhagalnaiya',
        'Daganbhuiyan',
        'Fulgazi',
        'Parshuram',
        'Sonagazi',
      ],
      'Noakhali': [
        'Noakhali Sadar',
        'Begumganj',
        'Chatkhil',
        'Companiganj',
        'Hatiya',
        'Kabirhat',
        'Senbagh',
        'Sonaimuri',
        'Subarnachar',
      ],
      'Lakshmipur': [
        'Lakshmipur Sadar',
        'Kamalnagar',
        'Raipur',
        'Ramganj',
        'Ramgati',
      ],
      'Bandarban': [
        'Bandarban Sadar',
        'Alikadam',
        'Lama',
        'Naikhongchhari',
        'Rowangchhari',
        'Ruma',
        'Thanchi',
      ],
      'Khagrachhari': [
        'Khagrachhari Sadar',
        'Dighinala',
        'Guimara',
        'Lakshmichhari',
        'Mahalchhari',
        'Manikchhari',
        'Matiranga',
        'Panchhari',
        'Ramgarh',
      ],
      'Rangamati': [
        'Rangamati Sadar',
        'Bagaichhari',
        'Barkal',
        'Belaichhari',
        'Juraichhari',
        'Kaptai',
        'Kawkhali',
        'Langadu',
        'Naniarchar',
        'Rajasthali',
      ],
    },
    'Rajshahi': {
      'Rajshahi': [
        'Boalia',
        'Motihar',
        'Rajpara',
        'Shah Makhdum',
        'Bagha',
        'Bagmara',
        'Charghat',
        'Durgapur',
        'Godagari',
        'Mohanpur',
        'Paba',
        'Puthia',
        'Tanore',
      ],
      'Bogura': [
        'Bogura Sadar',
        'Adamdighi',
        'Dhunat',
        'Dhupchanchia',
        'Gabtali',
        'Kahaloo',
        'Nandigram',
        'Sariakandi',
        'Shajahanpur',
        'Sherpur',
        'Shibganj',
        'Sonatola',
      ],
      'Pabna': [
        'Pabna Sadar',
        'Atgharia',
        'Bera',
        'Bhangura',
        'Chatmohar',
        'Faridpur',
        'Ishwardi',
        'Santhia',
        'Sujanagar',
      ],
      'Sirajganj': [
        'Sirajganj Sadar',
        'Belkuchi',
        'Chauhali',
        'Kamarkhanda',
        'Kazipur',
        'Raiganj',
        'Shahjadpur',
        'Tarash',
        'Ullahpara',
      ],
      'Naogaon': [
        'Naogaon Sadar',
        'Atrai',
        'Badalgachhi',
        'Dhamoirhat',
        'Manda',
        'Mohadevpur',
        'Niamatpur',
        'Patnitala',
        'Porsha',
        'Raninagar',
        'Sapahar',
      ],
      'Natore': [
        'Natore Sadar',
        'Bagatipara',
        'Baraigram',
        'Gurudaspur',
        'Lalpur',
        'Naldanga',
        'Singra',
      ],
      'Chapainawabganj': [
        'Chapainawabganj Sadar',
        'Bholahat',
        'Gomastapur',
        'Nachole',
        'Shibganj',
      ],
      'Joypurhat': [
        'Joypurhat Sadar',
        'Akkelpur',
        'Kalai',
        'Khetlal',
        'Panchbibi',
      ],
    },
    'Khulna': {
      'Khulna': [
        'Khulna Sadar',
        'Sonadanga',
        'Khalishpur',
        'Daulatpur',
        'Batiaghata',
        'Dacope',
        'Dighalia',
        'Dumuria',
        'Koyra',
        'Paikgachha',
        'Phultala',
        'Rupsha',
        'Terokhada',
      ],
      'Jashore': [
        'Jashore Sadar',
        'Abhaynagar',
        'Bagherpara',
        'Chaugachha',
        'Jhikargachha',
        'Keshabpur',
        'Manirampur',
        'Sharsha',
      ],
      'Satkhira': [
        'Satkhira Sadar',
        'Assasuni',
        'Debhata',
        'Kalaroa',
        'Kaliganj',
        'Shyamnagar',
        'Tala',
      ],
      'Bagerhat': [
        'Bagerhat Sadar',
        'Chitalmari',
        'Fakirhat',
        'Kachua',
        'Mollahat',
        'Mongla',
        'Morrelganj',
        'Rampal',
        'Sarankhola',
      ],
      'Kushtia': [
        'Kushtia Sadar',
        'Bheramara',
        'Daulatpur',
        'Khoksa',
        'Kumarkhali',
        'Mirpur',
      ],
      'Jhenaidah': [
        'Jhenaidah Sadar',
        'Harinakunda',
        'Kaliganj',
        'Kotchandpur',
        'Maheshpur',
        'Shailkupa',
      ],
      'Chuadanga': [
        'Chuadanga Sadar',
        'Alamdanga',
        'Damurhuda',
        'Jibannagar',
      ],
      'Magura': [
        'Magura Sadar',
        'Mohammadpur',
        'Shalikha',
        'Sreepur',
      ],
      'Meherpur': [
        'Meherpur Sadar',
        'Gangni',
        'Mujibnagar',
      ],
      'Narail': [
        'Narail Sadar',
        'Kalia',
        'Lohagara',
      ],
    },
    'Barishal': {
      'Barishal': [
        'Barishal Sadar',
        'Agailjhara',
        'Babuganj',
        'Bakerganj',
        'Banaripara',
        'Gaurnadi',
        'Hizla',
        'Mehendiganj',
        'Muladi',
        'Wazirpur',
      ],
      'Bhola': [
        'Bhola Sadar',
        'Borhanuddin',
        'Char Fasson',
        'Daulatkhan',
        'Lalmohan',
        'Manpura',
        'Tazumuddin',
      ],
      'Patuakhali': [
        'Patuakhali Sadar',
        'Bauphal',
        'Dashmina',
        'Dumki',
        'Galachipa',
        'Kalapara',
        'Mirzaganj',
        'Rangabali',
      ],
      'Pirojpur': [
        'Pirojpur Sadar',
        'Bhandaria',
        'Indurkani',
        'Kawkhali',
        'Mathbaria',
        'Nazirpur',
        'Nesarabad',
      ],
      'Barguna': [
        'Barguna Sadar',
        'Amtali',
        'Bamna',
        'Betagi',
        'Patharghata',
        'Taltali',
      ],
      'Jhalokati': [
        'Jhalokati Sadar',
        'Kathalia',
        'Nalchity',
        'Rajapur',
      ],
    },
    'Sylhet': {
      'Sylhet': [
        'Sylhet Sadar',
        'Balaganj',
        'Beanibazar',
        'Bishwanath',
        'Companiganj',
        'Dakshin Surma',
        'Fenchuganj',
        'Golapganj',
        'Gowainghat',
        'Jaintiapur',
        'Kanaighat',
        'Osmani Nagar',
        'Zakiganj',
      ],
      'Moulvibazar': [
        'Moulvibazar Sadar',
        'Barlekha',
        'Juri',
        'Kamalganj',
        'Kulaura',
        'Rajnagar',
        'Sreemangal',
      ],
      'Habiganj': [
        'Habiganj Sadar',
        'Ajmiriganj',
        'Bahubal',
        'Baniachong',
        'Chunarughat',
        'Lakhai',
        'Madhabpur',
        'Nabiganj',
        'Shayestaganj',
      ],
      'Sunamganj': [
        'Sunamganj Sadar',
        'Bishwamvarpur',
        'Chhatak',
        'Derai',
        'Dharamapasha',
        'Dowarabazar',
        'Jagannathpur',
        'Jamalganj',
        'Madhyanagar',
        'Shalla',
        'Shantiganj',
        'Tahirpur',
      ],
    },
    'Rangpur': {
      'Rangpur': [
        'Rangpur Sadar',
        'Badarganj',
        'Gangachhara',
        'Kaunia',
        'Mithapukur',
        'Pirgachha',
        'Pirganj',
        'Taraganj',
      ],
      'Dinajpur': [
        'Dinajpur Sadar',
        'Birampur',
        'Birganj',
        'Biral',
        'Bochaganj',
        'Chirirbandar',
        'Fulbari',
        'Ghoraghat',
        'Hakimpur',
        'Kaharole',
        'Khansama',
        'Nawabganj',
        'Parbatipur',
      ],
      'Gaibandha': [
        'Gaibandha Sadar',
        'Fulchhari',
        'Gobindaganj',
        'Palashbari',
        'Sadullapur',
        'Saghata',
        'Sundarganj',
      ],
      'Kurigram': [
        'Kurigram Sadar',
        'Bhurungamari',
        'Char Rajibpur',
        'Chilmari',
        'Nageshwari',
        'Phulbari',
        'Rajarhat',
        'Raomari',
        'Ulipur',
      ],
      'Lalmonirhat': [
        'Lalmonirhat Sadar',
        'Aditmari',
        'Hatibandha',
        'Kaliganj',
        'Patgram',
      ],
      'Nilphamari': [
        'Nilphamari Sadar',
        'Dimla',
        'Domar',
        'Jaldhaka',
        'Kishoreganj',
        'Saidpur',
      ],
      'Panchagarh': [
        'Panchagarh Sadar',
        'Atwari',
        'Boda',
        'Debiganj',
        'Tetulia',
      ],
      'Thakurgaon': [
        'Thakurgaon Sadar',
        'Baliadangi',
        'Haripur',
        'Pirganj',
        'Ranisankail',
      ],
    },
    'Mymensingh': {
      'Mymensingh': [
        'Mymensingh Sadar',
        'Bhaluka',
        'Dhobaura',
        'Fulbaria',
        'Gaffargaon',
        'Gauripur',
        'Haluaghat',
        'Ishwarganj',
        'Muktagachha',
        'Nandail',
        'Phulpur',
        'Tarakanda',
        'Trishal',
      ],
      'Jamalpur': [
        'Jamalpur Sadar',
        'Bakshiganj',
        'Dewanganj',
        'Islampur',
        'Madarganj',
        'Melandaha',
        'Sarishabari',
      ],
      'Netrokona': [
        'Netrokona Sadar',
        'Atpara',
        'Barhatta',
        'Durgapur',
        'Kalmakanda',
        'Kendua',
        'Khaliajuri',
        'Madan',
        'Mohanganj',
        'Purbadhala',
      ],
      'Sherpur': [
        'Sherpur Sadar',
        'Jhenaigati',
        'Nakla',
        'Nalitabari',
        'Sreebardi',
      ],
    },
  };

  static List<String> get divisions => hierarchy.keys.toList(growable: false);

  static List<String> districtsFor(String division) {
    final map = hierarchy[division] ?? hierarchy[defaultDivision]!;
    return map.keys.toList(growable: false);
  }

  static List<String> upazilasFor(String division, String district) {
    final distMap = hierarchy[division] ?? hierarchy[defaultDivision]!;
    return distMap[district] ?? distMap.values.first;
  }

  static String formatAddress({
    required String division,
    required String district,
    required String upazila,
    required String exactLocation,
  }) {
    final parts = <String>[
      if (exactLocation.trim().isNotEmpty) exactLocation.trim(),
      if (upazila.trim().isNotEmpty) upazila.trim(),
      if (district.trim().isNotEmpty) district.trim(),
      if (division.trim().isNotEmpty &&
          division.trim().toLowerCase() != district.trim().toLowerCase())
        '${division.trim()} Division',
    ];
    return parts.join(', ');
  }

  /// Parses an existing saved raw address string into structured Bangladesh location fields.
  static ({
    String division,
    String district,
    String upazila,
    String exactLocation,
  }) parseAddress(String rawAddress) {
    final trimmed = rawAddress.trim();
    if (trimmed.isEmpty) {
      return (
        division: defaultDivision,
        district: defaultDistrict,
        upazila: defaultUpazila,
        exactLocation: '',
      );
    }

    final lower = trimmed.toLowerCase();
    String matchedDivision = defaultDivision;
    String matchedDistrict = defaultDistrict;
    String matchedUpazila = defaultUpazila;
    bool foundArea = false;

    for (final divEntry in hierarchy.entries) {
      final divName = divEntry.key;
      for (final distEntry in divEntry.value.entries) {
        final distName = distEntry.key;
        final distMatches = lower.contains(distName.toLowerCase());
        for (final upaName in distEntry.value) {
          if (lower.contains(upaName.toLowerCase()) &&
              (distMatches || lower.contains(divName.toLowerCase()))) {
            matchedDivision = divName;
            matchedDistrict = distName;
            matchedUpazila = upaName;
            foundArea = true;
            break;
          }
        }
        if (foundArea) break;
      }
      if (foundArea) break;
    }

    if (!foundArea) {
      for (final divEntry in hierarchy.entries) {
        for (final distEntry in divEntry.value.entries) {
          if (lower.contains(distEntry.key.toLowerCase())) {
            matchedDivision = divEntry.key;
            matchedDistrict = distEntry.key;
            matchedUpazila = distEntry.value.first;
            foundArea = true;
            break;
          }
        }
        if (foundArea) break;
      }
    }

    // Extract the leading exact-location portion before the matched upazila/district segments.
    final segments = trimmed
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final filtered = <String>[];
    for (final seg in segments) {
      final segLower = seg.toLowerCase();
      final isBangladesh = segLower == 'bangladesh';
      final isDivision =
          segLower == matchedDivision.toLowerCase() ||
          segLower == '${matchedDivision.toLowerCase()} division';
      final isDistrict =
          segLower == matchedDistrict.toLowerCase() ||
          segLower.startsWith('${matchedDistrict.toLowerCase()} ');
      final isUpazila = segLower == matchedUpazila.toLowerCase();
      if (!isBangladesh && !isDivision && !isDistrict && !isUpazila) {
        filtered.add(seg);
      }
    }

    return (
      division: matchedDivision,
      district: matchedDistrict,
      upazila: matchedUpazila,
      exactLocation: filtered.isNotEmpty ? filtered.join(', ') : trimmed,
    );
  }
}
