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
  BlogCategory(name: 'Tümü', color: Color(0xFF1A1A2E), icon: Icons.apps_rounded),
  BlogCategory(name: 'Yazılım', color: Color(0xFFE91E63), icon: Icons.code_rounded),
  BlogCategory(name: 'Tasarım', color: Color(0xFF4CAF50), icon: Icons.palette_rounded),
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
  DiscoverTag(name: 'Yazılım', color: Color(0xFFE91E63), icon: Icons.code_rounded),
  DiscoverTag(name: 'Seyahat', color: Color(0xFF2196F3), icon: Icons.flight_rounded),
  DiscoverTag(name: 'Flutter', color: Color(0xFFFF9800), icon: Icons.flutter_dash),
  DiscoverTag(name: 'Tasarım', color: Color(0xFF4CAF50), icon: Icons.palette_rounded),
  DiscoverTag(name: 'Sanat', color: Color(0xFF00BCD4), icon: Icons.brush_rounded),
  DiscoverTag(name: 'Kariyer', color: Color(0xFFFF5722), icon: Icons.trending_up_rounded),
  DiscoverTag(name: 'Teknoloji', color: Color(0xFF673AB7), icon: Icons.memory_rounded),
  DiscoverTag(name: 'Bilim', color: Color(0xFFFF6F00), icon: Icons.science_rounded),
  DiscoverTag(name: 'Daha Fazla', color: Color(0xFF7C4DFF), icon: Icons.explore_rounded),
];

List<BlogShrink> allData = [
  BlogShrink(
    title: 'Kullanıcıların Seveceği Sistemler Tasarlamak',
    subtitle: 'UX tasarımında kullanıcı odaklı yaklaşımlar',
    comments: 24,
    time: '5 dk önce',
    author: 'Ayse Yilmaz',
    authorAvatar: '',
    university: 'Boğaziçi Üniversitesi',
    text:
        'Kullanıcı deneyimi tasarımı, modern yazılım geliştirmenin en kritik bileşenidir. '
        'Kullanıcıların bir sistemi benimsemesi için, sistemin onların ihtiyaçlarına '
        'doğal bir şekilde cevap vermesi gerekir. Bu yaklaşım, sadece görünümü değil, '
        'fonksiyonellik akışını, geri bildirim mekanizmalarını ve erişebilirliği de kapsar.\n\n'
        'Araştırmalar gösteriyor ki, kullanıcı merkezli tasarım yaklaşımı ile geliştirilen '
        'ürünler, geleneksel yöntemlerle geliştirilenlere kıyasla %40 daha yüksek '
        'benimseme oranına sahiptir. Bu fark, özellikle üniversite öğrencileri gibi '
        'teknolojiye yakın kullanıcı kitleleri için bile geçerlidir.\n\n'
        'İyi bir UX tasarımı için dikkat edilmesi gereken temel prensipler:\n'
        '1. Tutarlılık: Tüm arayüzde aynı kalıpları kullanın\n'
        '2. Geri bildirim: Her eylem için anında geri bildirim sağlayın\n'
        '3. Basitlik: Karmaşık görevleri küçük adımlara bölen\n'
        '4. Erişebilirlik: Herkesin kullanabileceği tasarımlar oluşturun',
    image:
        'https://cdn.dribbble.com/users/3807693/screenshots/16959518/media/921b60038850f869f8ed703e36b8382d.jpg',
    tColor: const Color(0xFF9C27B0),
    tName: 'Tasarım',
    readMinutes: 8,
    likes: 142,
  ),
  BlogShrink(
    title: 'Flutter ile Cross-Platform Geliştirme',
    subtitle: 'Tek kod tabanı, çoklu platform',
    comments: 18,
    time: '15 dk önce',
    author: 'Mehmet Kaya',
    university: 'ODTU',
    text:
        'Flutter, Google tarafından geliştirilen açık kaynaklı bir UI framework\'üdür. '
        'Tek bir kod tabanından iOS, Android, web ve masaüstü uygulamaları '
        'geliştirmenize olanak tanır. Dart programlama dili üzerine kurulu olan '
        'Flutter, yüksek performanslı ve görsel olarak etkileyici uygulamalar '
        'oluşturmak için ideal bir seçimdir.\n\n'
        'Flutter\'ın en büyük avantajlarından biri, hot reload özelliğidir. '
        'Kod değişikliklerini anında görebilmeniz, geliştirme sürecini önemli '
        'ölçüde hızlandırır. Ayrıca, zengin widget kütüphanesi sayesinde '
        'karmaşık arayüzleri kolayca oluşturabilirsiniz.',
    image:
        'https://images.unsplash.com/photo-1555066931-4365d14bab8c?w=800',
    tColor: const Color(0xFF2196F3),
    tName: 'Yazılım',
    readMinutes: 6,
    likes: 89,
  ),
  BlogShrink(
    title: 'Üniversite Hayatında Zaman Yönetimi',
    subtitle: 'Başarılı öğrencilerin sırları',
    comments: 32,
    time: '1 saat önce',
    author: 'Zeynep Demir',
    university: 'İstanbul Teknik Üniversitesi',
    text:
        'Üniversite hayatı, akademik başarı, sosyal aktiviteler ve kişisel gelişim '
        'arasında denge kurmayı gerektirir. Etkili zaman yönetimi, bu dengeyi '
        'sağlamanın anahtarıdır. Çalışmalara göre, başarılı öğrencilerin '
        'çoğunluğu belirli zaman yönetimi tekniklerini kullanmaktadır.',
    image:
        'https://images.unsplash.com/photo-1434030216411-0b793f4b4173?w=800',
    tColor: const Color(0xFFFF5722),
    tName: 'Kariyer',
    readMinutes: 4,
    likes: 203,
  ),
  BlogShrink(
    title: 'Yapay Zeka ve Gelecek',
    subtitle: 'AI teknolojilerinin dünyadaki etkisi',
    comments: 45,
    time: '2 saat önce',
    author: 'Ali Ozturk',
    university: 'Sabancı Üniversitesi',
    text:
        'Yapay zeka, günümüzün en hızlı gelişen teknoloji alanlarından biridir. '
        'Makine öğrenimi, derin öğrenme ve doğal dil işleme gibi alt dallar, '
        'hayatımızın hemen her alanında devrim yaratmaya devam ediyor.',
    image:
        'https://images.unsplash.com/photo-1677442136019-21780ecad995?w=800',
    tColor: const Color(0xFF673AB7),
    tName: 'Teknoloji',
    readMinutes: 7,
    likes: 315,
  ),
  BlogShrink(
    title: 'Erasmus Deneyimim: Barselona',
    subtitle: 'Bir dönem yurtdışında okumak',
    comments: 28,
    time: '3 saat önce',
    author: 'Elif Sahin',
    university: 'Koç Üniversitesi',
    text:
        'Erasmus programı, üniversite öğrencileri için eşsiz bir fırsat sunar. '
        'Barselona\'da geçirdiğim bir dönem, hem akademik hem de kişisel '
        'gelişimim açısından dönüm noktası oldu. Farklı kültürlerle tanışmak, '
        'yeni bir dil öğrenmek ve bağımsız yaşamayı deneyimlemek paha biçilmezdi.',
    image:
        'https://images.unsplash.com/photo-1583422409516-2895a77efded?w=800',
    tColor: const Color(0xFF00BCD4),
    tName: 'Seyahat',
    readMinutes: 10,
    likes: 178,
  ),
  BlogShrink(
    title: 'Minimalist Tasarım İlkeleri',
    subtitle: 'Az çoktur: sadelikte güzellik',
    comments: 15,
    time: '5 saat önce',
    author: 'Can Yildiz',
    university: 'Bilkent Üniversitesi',
    text:
        'Minimalizm, sadece bir tasarım trendi değil, bir felsefedir. '
        'Gereksiz unsurları çıkarıp öze odaklanmak, hem görsel hem de '
        'fonksiyonel açısından daha etkili sonuçlar doğuruyor.',
    image:
        'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=800',
    tColor: const Color(0xFF4CAF50),
    tName: 'Sanat',
    readMinutes: 5,
    likes: 97,
  ),
];
