import 'package:flutter/material.dart';
import 'package:portfolio/data/content/profile_content.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/utils/seo.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:portfolio/pages/web_ux/sections/about_section.dart';
import 'package:portfolio/pages/web_ux/sections/contact_section.dart';
import 'package:portfolio/pages/web_ux/sections/experience_section.dart';
import 'package:portfolio/pages/web_ux/sections/hero_section.dart';
import 'package:portfolio/pages/web_ux/sections/projects_section.dart';
import 'package:portfolio/pages/web_ux/sections/skills_section.dart';
import 'package:portfolio/pages/web_ux/web_section_id.dart';
import 'package:portfolio/pages/web_ux/widgets/mobile_bottom_nav.dart';
import 'package:portfolio/pages/web_ux/widgets/pastel_mesh.dart';
import 'package:portfolio/pages/web_ux/widgets/web_app_bar.dart';
import 'package:portfolio/utils/app_firebase_analytics.dart';
import 'package:portfolio/utils/breakpoints.dart';
import 'package:portfolio/widgets/fade_in.dart';
import 'package:portfolio/widgets/web_footer.dart';
import 'package:portfolio/widgets/web_theme.dart';

/// Home route: single long-scroll portfolio page.
class WebUxPage extends StatelessWidget {
  const WebUxPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Scoped theme for the web experience.
    return Title(
      title: Seo.homeTitle(profileContent),
      color: WebColors.background,
      child: const WebTheme(child: Scaffold(body: WebPortfolioLayout())),
    );
  }
}

class WebPortfolioLayout extends StatefulWidget {
  const WebPortfolioLayout({super.key});

  @override
  State<WebPortfolioLayout> createState() => _WebPortfolioLayoutState();
}

class _WebPortfolioLayoutState extends State<WebPortfolioLayout> {
  static const _scrollDuration = Duration(milliseconds: 600);

  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final Map<WebSectionId, GlobalKey> _sectionKeys = {for (final id in WebSectionId.values) id: GlobalKey()};
  final GlobalKey _viewportKey = GlobalKey();

  bool _spyLocked = false;

  /// Animates to [offset] with the nav selection pinned to [section].
  void _animateTo(double offset, WebSectionId? section) {
    _spyLocked = true;
    _activeSection.value = section;
    _scrollController.animateTo(offset, duration: _scrollDuration, curve: Curves.easeInOut).whenComplete(() {
      _spyLocked = false;
      if (mounted) _updateActiveSection();
    });
  }

  /// Section currently on screen (drives the phone bottom nav); null while the hero is showing.
  final ValueNotifier<WebSectionId?> _activeSection = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateActiveSection);
    SchedulerBinding.instance.addPostFrameCallback((_) => AppFirebaseAnalytics.logScreenViewEvent('WebUXPage'));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _activeSection.dispose();
    super.dispose();
  }

  /// Scroll-spy: the active section is the last one whose top has passed the reading line.
  void _updateActiveSection() {
    // While a nav click is animating the scroll, keep the clicked section selected
    // instead of flickering through every section on the way.
    if (_spyLocked || !_scrollController.hasClients) return;
    final viewport = _viewportKey.currentContext?.findRenderObject();
    if (viewport is! RenderBox || !viewport.attached) return;

    final position = _scrollController.position;
    WebSectionId? current;
    if (position.maxScrollExtent > 0 && position.pixels >= position.maxScrollExtent - 48) {
      current = WebSectionId.contact;
    } else {
      final readingLine = viewport.localToGlobal(Offset.zero).dy + viewport.size.height * 0.3;
      for (final section in WebSectionId.navItems) {
        final box = _sectionKeys[section]?.currentContext?.findRenderObject();
        if (box is! RenderBox || !box.attached) continue;
        if (box.localToGlobal(Offset.zero).dy <= readingLine) current = section;
      }
    }
    if (_activeSection.value != current) _activeSection.value = current;
  }

  void _scrollToSection(WebSectionId section) {
    if (_scaffoldKey.currentState?.isEndDrawerOpen ?? false) {
      Navigator.pop(context);
    }
    // The hero ("home") has no nav item, so it scrolls to the very top.
    if (section == WebSectionId.home) return _scrollToTop();
    final target = _sectionKeys[section]?.currentContext;
    if (target == null) return;
    final box = target.findRenderObject();
    if (box is! RenderBox || !_scrollController.hasClients) return;
    // Land the section just below the floating app bar instead of underneath it.
    final revealed = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset;
    final position = _scrollController.position;
    final offset = (revealed - WebAppBar.height(context) - 28).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    _animateTo(offset, section);
  }

  void _scrollToTop() => _animateTo(0, null);

  Widget _section(WebSectionId id, Widget child) => KeyedSubtree(key: _sectionKeys[id], child: child);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          _buildPage(context),
          if (context.isMobile) MobileBottomNav(active: _activeSection, onNavigate: _scrollToSection),
        ],
      ),
    );
  }

  Widget _buildPage(BuildContext context) {
    // Keep the nav highlight correct after resizes / rotation, which change layout without scrolling.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _updateActiveSection();
    });
    final contentWidth = context.isDesktop ? 1100.0 : 900.0;
    return Stack(
      children: [
        const Positioned.fill(child: PastelMesh()),
        SingleChildScrollView(
          key: _viewportKey,
          controller: _scrollController,
          padding: EdgeInsets.fromLTRB(
            context.pageHorizontalPadding,
            WebAppBar.height(context),
            context.pageHorizontalPadding,
            context.isMobile ? mobileBottomNavClearance(context) : 0,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: contentWidth),
              child: FadeIn(
                delay: 200,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _section(WebSectionId.home, HeroSection(onContact: () => _scrollToSection(WebSectionId.contact))),
                    _section(WebSectionId.about, const AboutSection()),
                    _section(WebSectionId.projects, const ProjectsSection()),
                    _section(WebSectionId.experience, const ExperienceSection()),
                    _section(WebSectionId.skills, const SkillsSection()),
                    _section(WebSectionId.contact, const ContactSection()),
                    const WebFooter(),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: WebAppBar(onNavigate: _scrollToSection, onLogoTap: _scrollToTop, active: _activeSection),
        ),
      ],
    );
  }
}
