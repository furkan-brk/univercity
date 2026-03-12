import 'package:flutter/material.dart';

class BlogShrink {
  BlogShrink({
    required this.tName,
    required this.tColor,
    required this.title,
    required this.text,
    required this.author,
    required this.image,
    required this.comments,
    required this.time,
    this.subtitle = '',
    this.readMinutes = 5,
    this.authorAvatar = '',
    this.university = '',
    this.likes = 0,
    this.isBookmarked = false,
  });

  final String title;
  final String subtitle;
  final String tName;
  final Color tColor;
  final String text;
  final String time;
  final String author;
  final String authorAvatar;
  final String university;
  final String image;
  final int comments;
  final int readMinutes;
  final int likes;
  final bool isBookmarked;
}

/// Category model for the horizontal category chips
class BlogCategory {
  const BlogCategory({
    required this.name,
    required this.color,
    required this.icon,
  });

  final String name;
  final Color color;
  final IconData icon;
}

const List<BlogCategory> blogCategories = [
  BlogCategory(name: 'Tumu', color: Color(0xFF1A1A2E), icon: Icons.apps_rounded),
  BlogCategory(name: 'Yazilim', color: Color(0xFFE91E63), icon: Icons.code_rounded),
  BlogCategory(name: 'Tasarim', color: Color(0xFF4CAF50), icon: Icons.palette_rounded),
  BlogCategory(name: 'Kariyer', color: Color(0xFFFF5722), icon: Icons.trending_up_rounded),
  BlogCategory(name: 'Bilim', color: Color(0xFF2196F3), icon: Icons.science_rounded),
  BlogCategory(name: 'Seyahat', color: Color(0xFF00BCD4), icon: Icons.flight_rounded),
  BlogCategory(name: 'Sanat', color: Color(0xFF9C27B0), icon: Icons.brush_rounded),
  BlogCategory(name: 'Teknoloji', color: Color(0xFF673AB7), icon: Icons.memory_rounded),
];

/// Discover grid tags with icons
class DiscoverTag {
  const DiscoverTag({
    required this.name,
    required this.color,
    required this.icon,
  });

  final String name;
  final Color color;
  final IconData icon;
}

const List<DiscoverTag> discoverTags = [
  DiscoverTag(name: 'Yazilim', color: Color(0xFFE91E63), icon: Icons.code_rounded),
  DiscoverTag(name: 'Seyahat', color: Color(0xFF2196F3), icon: Icons.flight_rounded),
  DiscoverTag(name: 'Flutter', color: Color(0xFFFF9800), icon: Icons.flutter_dash),
  DiscoverTag(name: 'Tasarim', color: Color(0xFF4CAF50), icon: Icons.palette_rounded),
  DiscoverTag(name: 'Sanat', color: Color(0xFF00BCD4), icon: Icons.brush_rounded),
  DiscoverTag(name: 'Kariyer', color: Color(0xFFFF5722), icon: Icons.trending_up_rounded),
  DiscoverTag(name: 'Teknoloji', color: Color(0xFF673AB7), icon: Icons.memory_rounded),
  DiscoverTag(name: 'Bilim', color: Color(0xFFFF6F00), icon: Icons.science_rounded),
  DiscoverTag(name: 'Daha Fazla', color: Color(0xFF7C4DFF), icon: Icons.explore_rounded),
];

List<BlogShrink> allData = [
  BlogShrink(
    title: 'Kullanicilarin Sevecegi Sistemler Tasarlamak',
    subtitle: 'UX tasariminda kullanici odakli yaklasimlar',
    comments: 24,
    time: '5 dk once',
    author: 'Ayse Yilmaz',
    authorAvatar: '',
    university: 'Bogazici Universitesi',
    text:
        'Kullanici deneyimi tasarimi, modern yazilim gelistirmenin en kritik bilesenidir. '
        'Kullanicilarin bir sistemi benimsemesi icin, sistemin onlarin ihtiyaclarina '
        'dogal bir sekilde cevap vermesi gerekir. Bu yaklasim, sadece gorunumu degil, '
        'fonksiyonellik akisini, geri bildirim mekanizmalarini ve erisebilirligi de kapsar.\n\n'
        'Arastirmalar gosteriyor ki, kullanici merkezli tasarim yaklasimi ile gelistirilen '
        'urunler, geleneksel yontemlerle gelistirilenlere kiyasla %40 daha yuksek '
        'benimseme oranina sahiptir. Bu fark, ozellikle universite ogrencileri gibi '
        'teknolojiye yakin kullanici kitleleri icin bile gecerlidir.\n\n'
        'Iyi bir UX tasarimi icin dikkat edilmesi gereken temel prensipler:\n'
        '1. Tutarlilik: Tum arayuzde ayni kaliplari kullanin\n'
        '2. Geri bildirim: Her eylem icin aninda geri bildirim saglayin\n'
        '3. Basitlik: Karmasik gorevleri kucuk adimlara bolen\n'
        '4. Erisebilirlik: Herkesin kullanabilecegi tasarimlar olusturun',
    image:
        'https://cdn.dribbble.com/users/3807693/screenshots/16959518/media/921b60038850f869f8ed703e36b8382d.jpg',
    tColor: const Color(0xFF9C27B0),
    tName: 'Tasarim',
    readMinutes: 8,
    likes: 142,
  ),
  BlogShrink(
    title: 'Flutter ile Cross-Platform Gelistirme',
    subtitle: 'Tek kod tabani, coklu platform',
    comments: 18,
    time: '15 dk once',
    author: 'Mehmet Kaya',
    university: 'ODTU',
    text:
        'Flutter, Google tarafindan gelistirilen acik kaynakli bir UI frameworkudur. '
        'Tek bir kod tabanindan iOS, Android, web ve masaustu uygulamalari '
        'gelistirmenize olanak tanir. Dart programlama dili uzerine kurulu olan '
        'Flutter, yuksek performansli ve gorsel olarak etkileyici uygulamalar '
        'olusturmak icin ideal bir secimdir.\n\n'
        'Flutter\'in en buyuk avantajlarindan biri, hot reload ozelligidir. '
        'Kod degisikliklerini aninda gorebilmeniz, gelistirme surecini onemli '
        'olcude hizlandirir. Ayrica, zengin widget kutuphanesi sayesinde '
        'karmasik arayuzleri kolayca olusturabilirsiniz.',
    image:
        'https://images.unsplash.com/photo-1555066931-4365d14bab8c?w=800',
    tColor: const Color(0xFF2196F3),
    tName: 'Yazilim',
    readMinutes: 6,
    likes: 89,
  ),
  BlogShrink(
    title: 'Universite Hayatinda Zaman Yonetimi',
    subtitle: 'Basarili ogrencilerin sirlari',
    comments: 32,
    time: '1 saat once',
    author: 'Zeynep Demir',
    university: 'Istanbul Teknik Universitesi',
    text:
        'Universite hayati, akademik basari, sosyal aktiviteler ve kisisel gelisim '
        'arasinda denge kurmayA gerektirir. Etkili zaman yonetimi, bu dengeyi '
        'saglamanin anahtaridir. Calismalara gore, basarili ogrencilerin '
        'cogunlugu belirli zaman yonetimi tekniklerini kullanmaktadir.',
    image:
        'https://images.unsplash.com/photo-1434030216411-0b793f4b4173?w=800',
    tColor: const Color(0xFFFF5722),
    tName: 'Kariyer',
    readMinutes: 4,
    likes: 203,
  ),
  BlogShrink(
    title: 'Yapay Zeka ve Gelecek',
    subtitle: 'AI teknolojilerinin dunyadaki etkisi',
    comments: 45,
    time: '2 saat once',
    author: 'Ali Ozturk',
    university: 'Sabanci Universitesi',
    text:
        'Yapay zeka, gunumuzun en hizli gelisen teknoloji alanlarindan biridir. '
        'Makine ogrenimi, derin ogrenme ve dogal dil isleme gibi alt dallar, '
        'hayatimizin hemen her alaninda devrim yaratmaya devam ediyor.',
    image:
        'https://images.unsplash.com/photo-1677442136019-21780ecad995?w=800',
    tColor: const Color(0xFF673AB7),
    tName: 'Teknoloji',
    readMinutes: 7,
    likes: 315,
  ),
  BlogShrink(
    title: 'Erasmus Deneyimim: Barselona',
    subtitle: 'Bir donem yurtdisinda okumak',
    comments: 28,
    time: '3 saat once',
    author: 'Elif Sahin',
    university: 'Koc Universitesi',
    text:
        'Erasmus programi, universite ogrencileri icin essiz bir firsat sunar. '
        'Barselona\'da gecirdigim bir donem, hem akademik hem de kisisel '
        'gelisimim acisindan donum noktasi oldu. Farkli kulturlerle tanismak, '
        'yeni bir dil ogrenmek ve bagimsiz yasamayi deneyimlemek paha bicilmezdi.',
    image:
        'https://images.unsplash.com/photo-1583422409516-2895a77efded?w=800',
    tColor: const Color(0xFF00BCD4),
    tName: 'Seyahat',
    readMinutes: 10,
    likes: 178,
  ),
  BlogShrink(
    title: 'Minimalist Tasarim Ilkeleri',
    subtitle: 'Az coktur: sadelikte guzellik',
    comments: 15,
    time: '5 saat once',
    author: 'Can Yildiz',
    university: 'Bilkent Universitesi',
    text:
        'Minimalizm, sadece bir tasarim trendi degil, bir felsefedir. '
        'Gereksiz unsurlari cikarip oze odaklanmak, hem gorsel hem de '
        'fonksiyonel acisindan daha etkili sonuclar doguruyor.',
    image:
        'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=800',
    tColor: const Color(0xFF4CAF50),
    tName: 'Sanat',
    readMinutes: 5,
    likes: 97,
  ),
];
