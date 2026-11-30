const kAppVersion = '1.0.0';

class Developer {
  const Developer({
    required this.nameEn,
    required this.nameAr,
    required this.roleEn,
    required this.roleAr,
    this.photoAsset,
    this.linkedin,
    this.github,
    this.whatsapp,
    this.email,
  });

  final String nameEn;
  final String nameAr;
  final String roleEn;
  final String roleAr;

  final String? photoAsset;

  final String? linkedin;

  final String? github;

  final String? whatsapp;
  final String? email;

  String name(bool isAr) => isAr ? nameAr : nameEn;
  String role(bool isAr) => isAr ? roleAr : roleEn;

  String get initials {
    final parts = nameEn
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2);
    final letters = parts.map((p) => p[0]).join().toUpperCase();
    return letters.isEmpty ? '?' : letters;
  }
}

const kDevelopers = <Developer>[
  Developer(
    nameEn: 'Tomas Ashraf Adly',
    nameAr: 'توماس اشرف عدلي',
    roleEn: 'Software Engineer||Flutter Developer',
    roleAr: 'Software Engineer||Flutter Developer',
    email: 'tomasashraf70@gmail.com',
    linkedin: 'https://www.linkedin.com/in/tomas-ashraf-adly-72659a1b5/',
    github: 'https://github.com/Tomas-Ashraf',
    whatsapp: '01229100673',
  ),
  Developer(
    nameEn: 'Dalia Ahmed Muhammed ',
    nameAr: 'داليا احمد محمد ',
    roleEn: 'Software Engineer||Flutter Developer',
    roleAr: 'Software Engineer||Flutter Developer',
    email: 'daliaahmeddd666@gmail.com',
    linkedin: 'https://www.linkedin.com/in/dalia-ahmed-2a370122b',
    // github: 'https://github.com/dalia-username',
    // whatsapp: '01000000000',
  ),
];
