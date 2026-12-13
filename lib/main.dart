import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const KanatciOktemPremiumApp());
}

class KanatciOktemPremiumApp extends StatelessWidget {
  const KanatciOktemPremiumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kanatçı Öktem - Saklı Bahçe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFDFDFD),
        primaryColor: const Color(0xFFD84315),
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>(); // Çekmeceyi açmak için
  bool _showFab = false;

  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _storyKey = GlobalKey(); 
  final GlobalKey _showcaseKey = GlobalKey();
  final GlobalKey _menuKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.offset > 500 && !_showFab) {
        setState(() => _showFab = true);
      } else if (_scrollController.offset <= 500 && _showFab) {
        setState(() => _showFab = false);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    if (key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  // Mobil menüden bir seçeneğe tıklandığında çekmeceyi kapatıp oraya kaydırır
  void _handleMobileMenuTap(GlobalKey key) {
    Navigator.pop(context); // Çekmeceyi kapat
    _scrollTo(key); // İlgili yere kaydır
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey, // Scaffold anahtarı eklendi
      
      // MOBİL İÇİN YANDAN AÇILAN ÇEKMECE (DRAWER)
      drawer: Drawer(
        backgroundColor: const Color(0xFF1C1917),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Colors.black,
                border: Border(bottom: BorderSide(color: Color(0xFFD84315), width: 2)),
              ),
              child: Center(
                child: Image.asset(
                  'assets/image_6ecf24.png',
                  height: 100,
                  errorBuilder: (context, error, stackTrace) => Text('Kanatçı Öktem', style: GoogleFonts.lobster(color: Colors.white, fontSize: 32)),
                ),
              ),
            ),
            _mobileNavItem(Icons.home, 'Ana Sayfa', () => _handleMobileMenuTap(_heroKey)),
            _mobileNavItem(Icons.auto_stories, 'Hikayemiz', () => _handleMobileMenuTap(_storyKey)),
            _mobileNavItem(Icons.restaurant_menu, 'Menü', () => _handleMobileMenuTap(_menuKey)),
            _mobileNavItem(Icons.contact_phone, 'İletişim', () => _handleMobileMenuTap(_contactKey)),
          ],
        ),
      ),

      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                const SizedBox(height: 80),
                Container(
                  key: _heroKey,
                  child: PremiumVideoHero(onMenuClick: () => _scrollTo(_menuKey)),
                ),
                Transform.translate(
                  offset: const Offset(0, -2),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFFFDFDFD),
                      image: DecorationImage(
                        image: AssetImage('assets/yemek4.jpg'), 
                        fit: BoxFit.cover,
                        opacity: 0.12, 
                      ),
                    ),
                    child: Column(
                      children: [
                        const QuickInfoSection(), 
                        Container(key: _storyKey, child: const VideoStorySection()),
                        const SizedBox(height: 80),
                        Container(key: _showcaseKey, child: const CinematicShowcase()),
                        const SizedBox(height: 80),
                        Container(key: _menuKey, child: const PremiumMenuSection()),
                        const SizedBox(height: 80),
                        const PremiumReviewsSection(),
                        const SizedBox(height: 80),
                        const InstagramIntegrationSection(), 
                        const SizedBox(height: 80),
                        Container(key: _contactKey, child: const LocationAndFooter()),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SolidNeonNavbar(
              onHomeTap: () => _scrollTo(_heroKey),
              onShowcaseTap: () => _scrollTo(_storyKey),
              onMenuTap: () => _scrollTo(_menuKey),
              onContactTap: () => _scrollTo(_contactKey),
              onMobileMenuTap: () => _scaffoldKey.currentState?.openDrawer(), // Hamburger ikonu için
            ),
          ),
        ],
      ),
    );
  }

  // Mobil Çekmece Menü Elemanı Tasarımı
  Widget _mobileNavItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFFFB74D)),
      title: Text(title, style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }
}

// ==================== 1. SİYAH NEON NAVBAR ====================
class SolidNeonNavbar extends StatelessWidget {
  final VoidCallback onHomeTap;
  final VoidCallback onShowcaseTap;
  final VoidCallback onMenuTap;
  final VoidCallback onContactTap;
  final VoidCallback onMobileMenuTap;

  const SolidNeonNavbar({
    super.key, 
    required this.onHomeTap, 
    required this.onShowcaseTap, 
    required this.onMenuTap, 
    required this.onContactTap,
    required this.onMobileMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 800;

    return Container(
      height: 80,
      color: Colors.black,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: onHomeTap,
              child: Text(
                'Kanatçı Öktem',
                style: GoogleFonts.lobster(fontSize: isDesktop ? 28 : 24, color: Colors.white, letterSpacing: 1, shadows: [Shadow(color: const Color(0xFFD84315).withOpacity(0.8), blurRadius: 10)]),
              ),
            ),
          ),
          if (isDesktop)
            Row(
              children: [
                _navItem('Ana Sayfa', onHomeTap),
                _navItem('Hikayemiz', onShowcaseTap),
                _navItem('Menü', onMenuTap),
                _navItem('İletişim', onContactTap),
              ],
            )
          else
            // Mobilde Hamburger Menü İkonu
            IconButton(
              icon: const Icon(Icons.menu, color: Color(0xFFFFB74D), size: 30),
              onPressed: onMobileMenuTap,
            ),
        ],
      ),
    );
  }

  Widget _navItem(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(left: 30),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Text(title, style: GoogleFonts.poppins(color: const Color(0xFFFFB74D), fontSize: 15, fontWeight: FontWeight.w600, shadows: [Shadow(color: const Color(0xFFD84315).withOpacity(0.6), blurRadius: 8)])),
        ),
      ),
    );
  }
}

// ==================== 2. VİDEO HERO & METİN ====================
class PremiumVideoHero extends StatefulWidget {
  final VoidCallback onMenuClick;
  const PremiumVideoHero({super.key, required this.onMenuClick});

  @override
  State<PremiumVideoHero> createState() => _PremiumVideoHeroState();
}

class _PremiumVideoHeroState extends State<PremiumVideoHero> with SingleTickerProviderStateMixin {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));
    _fadeController.forward();

    _videoController = VideoPlayerController.asset('assets/video1.mp4')
      ..initialize().then((_) {
        _videoController!.setVolume(0.0);
        _videoController!.setLooping(true);
        _videoController!.play();
        setState(() {
          _isVideoInitialized = true;
        });
      });
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 600;

    return ClipRect(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.85,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_isVideoInitialized && _videoController != null)
              FittedBox(fit: BoxFit.cover, child: SizedBox(width: _videoController!.value.size.width, height: _videoController!.value.size.height, child: VideoPlayer(_videoController!)))
            else
              Container(color: const Color(0xFF1C1917)),

            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(0.6), Colors.transparent, const Color(0xFFFDFDFD).withOpacity(0.5), const Color(0xFFFDFDFD)],
                  stops: const [0.0, 0.4, 0.8, 1.0],
                ),
              ),
            ),

            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Image.asset('assets/image_6ecf24.png', height: isDesktop ? 300 : 200, fit: BoxFit.contain, errorBuilder: (context, error, stackTrace) => const SizedBox()),
                ),
                const SizedBox(height: 30),
                Text('Kanatçı Öktem', textAlign: TextAlign.center, style: GoogleFonts.lobster(fontSize: isDesktop ? 80 : 50, color: Colors.white, letterSpacing: 2, shadows: [const Shadow(color: Colors.black54, blurRadius: 15, offset: Offset(0, 5))])),
                Text('Saklı Bahçe', style: GoogleFonts.montserrat(fontSize: isDesktop ? 22 : 16, fontWeight: FontWeight.w300, color: const Color(0xFFFFCC80), letterSpacing: 8)),
                const SizedBox(height: 50),
                ElevatedButton.icon(
                  onPressed: widget.onMenuClick,
                  icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                  label: Text('MENÜYÜ GÖR', style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black.withOpacity(0.4),
                    padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 30, vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50), side: const BorderSide(color: Color(0xFFD84315), width: 2)),
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== 2.5 HIZLI BİLGİ ====================
class QuickInfoSection extends StatelessWidget {
  const QuickInfoSection({super.key});
  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 600;
    return Container(
      width: double.infinity,
      color: Colors.transparent,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 60 : 20, vertical: isDesktop ? 100 : 60),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              Text('Ateşin Lezzete Dönüştüğü An', textAlign: TextAlign.center, style: GoogleFonts.lobster(fontSize: isDesktop ? 48 : 36, color: const Color(0xFF2D1B15))),
              const SizedBox(height: 35),
              Text('Darıca\'nın merkezinde, özenle seçilmiş etlerin mangal ateşiyle buluştuğu nokta. Kanatçı Öktem Saklı Bahçe\'de ailenizle beraber eşsiz bir gastronomi deneyimine davetlisiniz.', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: isDesktop ? 20 : 16, color: Colors.grey[800], height: 1.8, fontWeight: FontWeight.w300)),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== 3. KARE VİDEO BÖLÜMLERİ ====================
class SquareVideoPlayer extends StatefulWidget {
  final String videoPath;
  const SquareVideoPlayer({super.key, required this.videoPath});

  @override
  State<SquareVideoPlayer> createState() => _SquareVideoPlayerState();
}

class _SquareVideoPlayerState extends State<SquareVideoPlayer> {
  late VideoPlayerController _controller;
  bool _isInit = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.videoPath)
      ..initialize().then((_) {
        _controller.setVolume(0.0);
        _controller.setLooping(true);
        _controller.play();
        setState(() { _isInit = true; });
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mobilde video genişliğini ekran genişliğine uydurarak taşmayı engeller
    final double size = MediaQuery.of(context).size.width > 500 ? 450 : MediaQuery.of(context).size.width * 0.9;
    
    return Container(
      width: size,
      height: size, 
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: _isInit 
            ? FittedBox(fit: BoxFit.cover, child: SizedBox(width: _controller.value.size.width, height: _controller.value.size.height, child: VideoPlayer(_controller)))
            : Container(color: Colors.grey[200], child: const Center(child: CircularProgressIndicator(color: Color(0xFFD84315)))),
      ),
    );
  }
}

class VideoStorySection extends StatelessWidget {
  const VideoStorySection({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 900;
    
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 100 : 20),
      child: Column(
        children: [
          _buildStoryRow(
            context: context,
            videoPath: 'assets/video2.mp4',
            title: 'Közde Pişen Ustalık',
            desc: 'Yılların getirdiği tecrübeyle etlerimiz, ateşin tam kalbinde mühürleniyor. Dışında çıtır çıtır bir doku, içinde ise suyunu kaybetmemiş lokum gibi bir lezzet sunuyoruz.',
            imageOnLeft: true,
            isDesktop: isDesktop,
          ),
          SizedBox(height: isDesktop ? 80 : 60),
          _buildStoryRow(
            context: context,
            videoPath: 'assets/video3.mp4',
            title: 'Görsel Bir Şölen',
            desc: 'Yemek yemeden önce göz doyuran sunumlarımızla fark yaratıyoruz. Her bir tabak, iştahınızı açacak özenle ve taptaze ürünlerle hazırlanıyor.',
            imageOnLeft: false, 
            isDesktop: isDesktop,
          ),
          SizedBox(height: isDesktop ? 80 : 60),
          _buildStoryRow(
            context: context,
            videoPath: 'assets/video5.mp4',
            title: 'Sıcak Bir Atmosfer',
            desc: 'Sadece yemek yediğiniz değil, aileniz ve sevdiklerinizle keyifli anılar biriktirebileceğiniz samimi ve huzurlu Saklı Bahçe konsepti.',
            imageOnLeft: true,
            isDesktop: isDesktop,
          ),
        ],
      ),
    );
  }

  Widget _buildStoryRow({required BuildContext context, required String videoPath, required String title, required String desc, required bool imageOnLeft, required bool isDesktop}) {
    List<Widget> children = [
      SquareVideoPlayer(videoPath: videoPath),
      SizedBox(width: isDesktop ? 60 : 0, height: isDesktop ? 0 : 30),
      Expanded(
        flex: isDesktop ? 1 : 0,
        child: Column(
          crossAxisAlignment: isDesktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            Text(title, style: GoogleFonts.lobster(fontSize: isDesktop ? 36 : 30, color: const Color(0xFFD84315)), textAlign: isDesktop ? TextAlign.left : TextAlign.center),
            const SizedBox(height: 15),
            Text(desc, style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[800], height: 1.8), textAlign: isDesktop ? TextAlign.left : TextAlign.center),
          ],
        ),
      ),
    ];

    if (!isDesktop) return Column(children: children);
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.center, children: imageOnLeft ? children : children.reversed.toList());
  }
}

// ==================== 4. IPHONE & INSTAGRAM BÖLÜMÜ ====================
class InstagramIntegrationSection extends StatelessWidget {
  const InstagramIntegrationSection({super.key});

  Future<void> _launchInstagram() async {
    final Uri url = Uri.parse('https://www.instagram.com/kanatcioktem');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 900;
    
    Widget iphoneMockup = Container(
      width: 280, height: 560,
      decoration: BoxDecoration(
        color: Colors.black, 
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.grey.shade300, width: 4),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 30, offset: const Offset(10, 15))],
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(36), 
            child: Image.asset(
              'assets/instagram_profile.jpeg', 
              fit: BoxFit.cover, 
              width: double.infinity, 
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey[900], child: const Center(child: Icon(Icons.image_not_supported, color: Colors.white, size: 40))),
            )
          ),
          Container(width: 120, height: 25, decoration: const BoxDecoration(color: Colors.black, borderRadius: BorderRadius.only(bottomLeft: Radius.circular(15), bottomRight: Radius.circular(15)))),
        ],
      ),
    );

    List<Widget> content = [
      iphoneMockup,
      SizedBox(width: isDesktop ? 80 : 0, height: isDesktop ? 0 : 40),
      Expanded(
        flex: isDesktop ? 1 : 0,
        child: Column(
          crossAxisAlignment: isDesktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF833AB4), Color(0xFFFD1D1D), Color(0xFFF56040)]), borderRadius: BorderRadius.circular(20)),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.camera_alt, color: Colors.white, size: 20), SizedBox(width: 8), Text('Bizi Takip Edin', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))]),
            ),
            const SizedBox(height: 20),
            Text('Lezzet Şölenine\nInstagram\'da Katılın!', style: GoogleFonts.lobster(fontSize: isDesktop ? 42 : 32, color: const Color(0xFF2D1B15)), textAlign: isDesktop ? TextAlign.left : TextAlign.center),
            const SizedBox(height: 20),
            Text('En yeni lezzetlerimiz, canlı atmosferimiz ve size özel kampanyalardan ilk sizin haberiniz olsun. Gönderilerimize göz atın ve Saklı Bahçe ailesine katılın.', style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[800], height: 1.8), textAlign: isDesktop ? TextAlign.left : TextAlign.center),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _launchInstagram,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD84315), padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
              child: Text('@kanatcioktem', style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    ];

    return Container(
      color: Colors.transparent, 
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 120 : 20, vertical: isDesktop ? 80 : 40),
      child: isDesktop ? Row(mainAxisAlignment: MainAxisAlignment.center, children: content) : Column(children: content),
    );
  }
}

// ==================== 5. SİNEMATİK VITRIN ====================
class CinematicShowcase extends StatelessWidget {
  const CinematicShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 800;
    final List<Map<String, String>> showcaseItems = [
      {'img': 'assets/yemek1.jpg', 'title': 'İmza Kanatlarımız', 'desc': 'Közde yavaş yavaş pişen çıtır lezzet.'},
      {'img': 'assets/yemek8.jpg', 'title': 'Zırh Kıyma Kebap', 'desc': 'Usta ellerden çıkan mükemmel denge.'},
      {'img': 'assets/yemek11.jpg', 'title': 'Taze Meze Çeşitleri', 'desc': 'Günlük hazırlanan yöresel tatlar.'},
      {'img': 'assets/yemek3.jpg', 'title': 'Sıcak Başlangıçlar', 'desc': 'İçinizi ısıtacak enfes çorbalar.'},
      {'img': 'assets/yemek12.jpg', 'title': 'Tatlı Bir Son', 'desc': 'Özenle hazırlanmış enfes tatlılar.'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: EdgeInsets.symmetric(horizontal: isDesktop ? 100 : 20), child: Text('Öne Çıkan Lezzetler', style: GoogleFonts.lobster(fontSize: isDesktop ? 42 : 36, color: const Color(0xFFD84315)))),
        const SizedBox(height: 40),
        SizedBox(
          height: 450,
          child: ListView.builder(
            scrollDirection: Axis.horizontal, physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: isDesktop ? 100 : 20),
            itemCount: showcaseItems.length, itemBuilder: (context, index) { return ShowcaseCard(item: showcaseItems[index]); },
          ),
        ),
      ],
    );
  }
}

class ShowcaseCard extends StatefulWidget {
  final Map<String, String> item;
  const ShowcaseCard({super.key, required this.item});
  @override
  State<ShowcaseCard> createState() => _ShowcaseCardState();
}

class _ShowcaseCardState extends State<ShowcaseCard> {
  bool _isHovered = false;
  @override
  Widget build(BuildContext context) {
    // Mobil ekranlarda genişliği taşmaması için biraz daraltıyoruz
    double cardWidth = MediaQuery.of(context).size.width > 380 ? 320 : MediaQuery.of(context).size.width * 0.8;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true), onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300), curve: Curves.easeOut, width: cardWidth, margin: const EdgeInsets.only(right: 30),
        transform: Matrix4.identity()..scale(_isHovered ? 1.03 : 1.0),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(_isHovered ? 0.3 : 0.15), blurRadius: _isHovered ? 20 : 10, offset: const Offset(0, 10))]),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(widget.item['img']!, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey[300])),
              Positioned(bottom: 0, left: 0, right: 0, height: 200, child: Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black.withOpacity(0.9), Colors.transparent])))),
              Positioned(
                bottom: 30, left: 25, right: 25,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.item['title']!, style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 8),
                    Text(widget.item['desc']!, style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70, height: 1.5), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== 6. PREMIUM MENÜ ====================
class PremiumMenuSection extends StatelessWidget {
  const PremiumMenuSection({super.key});
  final Map<String, List<Map<String, String>>> fullMenu = const {
    'Başlangıçlar': [{'name': 'Tavuk Suyu Çorbası', 'price': '120₺', 'desc': ''}, {'name': 'Ezogelin Çorbası', 'price': '110₺', 'desc': ''}, {'name': 'Patates Kızartması', 'price': '110₺', 'desc': ''}, {'name': 'Haydari', 'price': '50₺', 'desc': ''}, {'name': 'Ezme', 'price': '50₺', 'desc': ''}, {'name': 'Soslu Ekmek (4 Dilim)', 'price': '50₺', 'desc': ''}],
    'Izgaralar': [{'name': 'Kanat', 'price': '420₺', 'desc': 'Közlenmiş domates, biber ve soslu ekmek ile'}, {'name': 'Tavuk Şiş', 'price': '400₺', 'desc': 'Közlenmiş domates, biber ve soslu ekmek ile'}, {'name': 'Tavuk Pirzola', 'price': '400₺', 'desc': 'Közlenmiş domates, biber ve soslu ekmek ile'}, {'name': 'Adana Kebap', 'price': '510₺', 'desc': 'Közlenmiş domates, biber ile'}, {'name': 'Urfa Kebap', 'price': '510₺', 'desc': 'Közlenmiş domates, biber ile'}, {'name': 'Beyti Sarma', 'price': '530₺', 'desc': 'Lavaşa sarılı, üzerine domates sosu ve yoğurt ilavesi ile'}, {'name': 'Patlıcanlı Kebap', 'price': '530₺', 'desc': 'Kebap eti, közlenmiş domates, soğan ve biber ile'}, {'name': 'Karışık Izgara (Tek Kişilik)', 'price': '580₺', 'desc': 'İki parça kanat, tavuk göğüs, bonfile, kebap eti'}, {'name': 'Izgara Köfte', 'price': '440₺', 'desc': 'Közlenmiş domates, biber ve soslu ekmek ile'}, {'name': 'Adana Dürüm', 'price': '300₺', 'desc': 'Günlük lavaş ile'}, {'name': 'Urfa Dürüm', 'price': '300₺', 'desc': 'Günlük lavaş ile'}, {'name': 'Tavuk Şiş Dürüm', 'price': '290₺', 'desc': 'Günlük lavaş ile'}, {'name': 'Köfte Dürüm', 'price': '300₺', 'desc': '3 ad. köfte, marul ve soğan ile'}],
    'Salatalar': [{'name': 'Mevsim Salata', 'price': '120₺', 'desc': 'Tek kişilik'}, {'name': 'Çoban Salata', 'price': '120₺', 'desc': 'Tek kişilik'}, {'name': 'Gavurdağı Salata', 'price': '140₺', 'desc': 'Tek kişilik'}],
    'Diyet Menü': [{'name': 'Tavuk Şiş Salata', 'price': '450₺', 'desc': 'Çoban salatası üstüne tavuk şiş ile'}],
    'Tatlılar': [{'name': 'Kemal Paşa', 'price': '150₺', 'desc': 'Tahin ve fındık ile'}, {'name': 'Fırın Sütlaç', 'price': '150₺', 'desc': 'Fındık ile +10₺'}, {'name': 'İrmik Helvası', 'price': '200₺', 'desc': 'Dondurma İle'}, {'name': 'Dondurma', 'price': '90₺', 'desc': 'Tek Top'}],
    'İçecekler': [{'name': 'Coca Cola / Fanta / Sprite', 'price': '80₺', 'desc': ''}, {'name': 'Ayran / Şalgam', 'price': '80₺', 'desc': ''}, {'name': 'Soda', 'price': '60₺', 'desc': ''}, {'name': 'Su', 'price': '30₺', 'desc': ''}, {'name': 'Çay', 'price': '50₺', 'desc': 'İlk Çay İkramımızdır'}, {'name': 'Türk Kahvesi', 'price': '150₺', 'desc': ''}]
  };
  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 900;
    return Container(
      color: Colors.transparent, 
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 100 : 20, vertical: 80),
      child: Column(
        children: [
          Text('MENÜ', style: GoogleFonts.lobster(fontSize: 56, color: const Color(0xFFD84315), letterSpacing: 3)), const SizedBox(height: 10), Container(width: 80, height: 4, color: const Color(0xFFD84315)), const SizedBox(height: 80),
          ...fullMenu.entries.map((category) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category.key, style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B15))), const Divider(color: Colors.grey, thickness: 1, height: 30), const SizedBox(height: 20),
                Wrap(
                  spacing: 40, runSpacing: 20,
                  children: category.value.map((item) {
                    return SizedBox(
                      width: isDesktop ? (MediaQuery.of(context).size.width - 240) / 2 : double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(item['name']!, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF1C1917))),
                              Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: LayoutBuilder(builder: (context, constraints) { return Text('.' * (constraints.maxWidth / 4).floor(), maxLines: 1, style: TextStyle(color: Colors.grey[400])); }))),
                              Text(item['price']!, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFFD84315))),
                            ],
                          ),
                          if (item['desc']!.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(item['desc']!, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[500], fontStyle: FontStyle.italic))),
                          const SizedBox(height: 20),
                        ],
                      ),
                    );
                  }).toList(),
                ), const SizedBox(height: 50),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }
}

class PremiumReviewsSection extends StatelessWidget {
  const PremiumReviewsSection({super.key});
  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 800;
    final List<Map<String, String>> reviews = [
      {'name': 'Ahmet Yılmaz', 'comment': 'Darıca civarında yediğim en iyi kanat, sosu muazzamdı. Ailece çok sevdik.'},
      {'name': 'Elif Kaya', 'comment': 'Mezeler çok taze, çalışanlar çok ilgiliydi. Kesinlikle tavsiye ederim.'},
      {'name': 'Caner Demir', 'comment': 'Zırh kıyma kebabı harikaydı, bahçenin atmosferi de oldukça dinlendirici.'},
      {'name': 'Ayşe Çelik', 'comment': 'Hem porsiyonlar doyurucu hem de personel güler yüzlü. Favori mekanımız oldu.'},
    ];
    return Column(
      children: [
        Text('Müşterilerimiz Ne Diyor?', style: GoogleFonts.lobster(fontSize: isDesktop ? 42 : 36, color: const Color(0xFF3E2723)), textAlign: TextAlign.center), const SizedBox(height: 15), Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (index) => const Icon(Icons.star, color: Colors.amber, size: 30))), const SizedBox(height: 50),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Wrap(
            spacing: 30, runSpacing: 30, alignment: WrapAlignment.center,
            children: reviews.map((review) {
              // Mobilde tam genişlik almasını sağlar
              double cardWidth = isDesktop ? 350 : MediaQuery.of(context).size.width * 0.9;
              return Container(
                width: cardWidth, padding: const EdgeInsets.all(30), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border(top: BorderSide(color: const Color(0xFFD84315).withOpacity(0.8), width: 4)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))]),
                child: Stack(
                  children: [
                    Positioned(right: -10, top: -10, child: Icon(Icons.format_quote, size: 80, color: Colors.grey.withOpacity(0.1))),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(radius: 25, backgroundColor: const Color(0xFFD84315), child: Text(review['name']![0], style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))), const SizedBox(width: 15),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(review['name']!, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF3E2723))), Row(children: List.generate(5, (i) => const Icon(Icons.star, color: Colors.amber, size: 14)))])),
                          ],
                        ), const SizedBox(height: 20), Text('"${review['comment']!}"', style: GoogleFonts.poppins(color: Colors.grey[700], fontStyle: FontStyle.italic, fontSize: 15, height: 1.5)), const SizedBox(height: 20),
                        Row(children: [const Icon(Icons.verified, color: Colors.green, size: 16), const SizedBox(width: 5), Text('Google Yorumu', style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.w500))]),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class LocationAndFooter extends StatelessWidget {
  const LocationAndFooter({super.key});
  Future<void> _launchCall() async { final Uri url = Uri.parse('tel:+902627457676'); if (await canLaunchUrl(url)) { await launchUrl(url); } }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1C1917), padding: const EdgeInsets.only(top: 80, bottom: 40, left: 20, right: 20),
      child: Column(
        children: [
          Wrap(
            spacing: 50, runSpacing: 40, alignment: WrapAlignment.center,
            children: [
              _buildLocationCard(),
              _buildInfo(Icons.phone, 'İletişim', 'Tel: 0262 745 76 76\nInstagram: @kanatcioktem', _launchCall),
              _buildInfo(Icons.access_time, 'Çalışma Saatleri', 'Salı - Pazar\n10:00 - 23:00\n(Pazartesi Kapalı)', null),
            ],
          ), const SizedBox(height: 80), const Divider(color: Colors.white24), const SizedBox(height: 30), Text('Kanatçı Öktem - Saklı Bahçe', style: GoogleFonts.lobster(color: Colors.white, fontSize: 32, letterSpacing: 2)), const SizedBox(height: 10), Text('Tasarım ve Geliştirme: Berke Berat Güneş | @gunes.berkee', style: GoogleFonts.poppins(color: Colors.orange[200], fontSize: 13, letterSpacing: 1)),
        ],
      ),
    );
  }

  Widget _buildLocationCard() {
    return SizedBox(
      width: 280,
      child: Column(
        children: [
          Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: const Color(0xFFD84315).withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.location_on, color: Color(0xFFD84315), size: 30)), const SizedBox(height: 20), Text('Adres', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)), const SizedBox(height: 10), Text('Fevziçakmak Mahallesi, İstasyon Cd. No:296\n41700 Darıca/Kocaeli', textAlign: TextAlign.center, style: GoogleFonts.poppins(color: Colors.grey[400], height: 1.6)),
        ],
      ),
    );
  }

  Widget _buildInfo(IconData icon, String title, String desc, VoidCallback? onTap) {
    return SizedBox(
      width: 280,
      child: Column(
        children: [
          Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: const Color(0xFFD84315).withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: const Color(0xFFD84315), size: 30)), const SizedBox(height: 20), Text(title, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)), const SizedBox(height: 10), MouseRegion(cursor: onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic, child: GestureDetector(onTap: onTap, child: Text(desc, textAlign: TextAlign.center, style: GoogleFonts.poppins(color: Colors.grey[400], height: 1.6)))),
        ],
      ),
    );
  }
}