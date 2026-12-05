import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:portfolio/pages/web_ux/sections/about_section.dart';
import 'package:portfolio/pages/web_ux/sections/contact_section.dart';
import 'package:portfolio/pages/web_ux/sections/experience_section.dart';
import 'package:portfolio/pages/web_ux/sections/hero_section.dart';
import 'package:portfolio/pages/web_ux/sections/projects_section.dart';
import 'package:portfolio/pages/web_ux/sections/skills_section.dart';
import 'package:portfolio/pages/web_ux/web_section_id.dart';
import 'package:portfolio/pages/web_ux/widgets/web_app_bar.dart';
import 'package:portfolio/pages/web_ux/widgets/web_nav_drawer.dart';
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
    return const WebTheme(child: Scaffold(body: WebPortfolioLayout()));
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

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) => AppFirebaseAnalytics.logScreenViewEvent('WebUXPage'));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSection(WebSectionId section) {
    if (_scaffoldKey.currentState?.isEndDrawerOpen ?? false) {
      Navigator.pop(context);
    }
    final target = _sectionKeys[section]?.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(target, duration: _scrollDuration, curve: Curves.easeInOut);
  }

  void _scrollToTop() => _scrollController.animateTo(0, duration: _scrollDuration, curve: Curves.easeInOut);

  Widget _section(WebSectionId id, Widget child) => KeyedSubtree(key: _sectionKeys[id], child: child);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.transparent,
      endDrawer: context.isDesktop ? null : WebNavDrawer(onNavigate: _scrollToSection),
      body: Column(
        children: [
          WebAppBar(
            onNavigate: _scrollToSection,
            onLogoTap: _scrollToTop,
            onMenuTap: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(horizontal: context.pageHorizontalPadding),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: FadeIn(
                    delay: 200,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _section(
                          WebSectionId.home,
                          HeroSection(onContact: () => _scrollToSection(WebSectionId.contact)),
                        ),
                        _section(WebSectionId.about, const AboutSection()),
                        _section(WebSectionId.experience, const ExperienceSection()),
                        _section(WebSectionId.projects, const ProjectsSection()),
                        _section(WebSectionId.skills, const SkillsSection()),
                        _section(WebSectionId.contact, const ContactSection()),
                        const WebFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
