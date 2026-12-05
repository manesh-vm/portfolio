import 'package:portfolio/data/models/models.dart';

/// Work history, most recent first.
const List<ExperienceItem> experienceContent = [
  ExperienceItem(
    title: 'Senior Software Engineer - Mobile Apps',
    company: 'Sierra ODC Pvt Ltd, Coimbatore',
    logo: 'assets/images/company_logos/company-logo-sierra.png',
    duration: 'Feb 2026 - Nov 2026',
    highlights: [
      'Integrated RFID scanning hardware into an enterprise .NET MAUI app to automate tracking of 100+ assets across 15+ locations, cutting manual data entry and improving inventory accuracy.',
      'Owned performance optimization, security hardening, and release pipelines for enterprise .NET MAUI apps, improving performance by 35% in key modules.',
    ],
  ),
  ExperienceItem(
    title: 'Senior Software Engineer',
    company: 'Beinex Consulting Pvt Ltd, Kochi',
    logo: 'assets/images/company_logos/company-logo-beinex.jpg',
    duration: 'Apr 2022 - Oct 2025',
    highlights: [
      'Built the offline-first Flutter mobile app for a UAE government statistics platform, using BLoC and Clean Architecture and bringing key features of the live web platform to mobile, including ArcGIS geospatial maps and role-based access to restricted data; contributed to a 60% increase in platform user adoption and was recognized with the "Legacy of Project Excellence" award for contributions to the project.',
      'Led architecture for a Flutter app on an existing GetX + MVVM codebase, reducing UI latency with targeted widget rebuilds, isolates, local-first caching, paginated lists, and lazy-loaded controllers.',
      'Built Node.js APIs and patient-care services for the TAMM Portal, a UAE government platform.',
      'Owned end-to-end releases across Android, iOS, macOS, Linux, and Windows on a weekly cadence using CI/CD, keeping production stable.',
      'Mentored 2 developers and led code reviews to enforce code quality standards.',
      'Built Beinex Engage, a cross-platform Flutter desktop app using Clean Architecture and Drift, giving the team usage and productivity insights.',
    ],
  ),
  ExperienceItem(
    title: 'Flutter Developer',
    company: 'Cocoalabs India Pvt Ltd, Koratty',
    logo: 'assets/images/company_logos/company-logo-cocoalabs.png',
    duration: 'Apr 2021 - Apr 2022',
    highlights: [
      'Built and deployed Flutter apps for 3 clients.',
      'Integrated payment and banking APIs, enabling in-app payments, wallets, and virtual bank accounts.',
      'Mentored junior developers and conducted code reviews to improve code quality.',
    ],
  ),
  ExperienceItem(
    title: 'App Developer',
    company: 'Grapes Innovative Solutions, Chalakudy',
    logo: 'assets/images/company_logos/company-logo-grapes.jpg',
    duration: 'Feb 2019 - Mar 2021',
    highlights: [
      'Built and maintained 5+ native Android and Flutter apps used across 100+ hospitals, with secure real-time sync across multiple backends (ASP.NET Core SignalR, REST APIs).',
      'Built a patient app for health records, appointment booking, and payments, cutting administrative overhead by 20% and driving 30% higher patient adoption within 6 months.',
    ],
  ),
  ExperienceItem(
    title: 'Android Developer',
    company: 'Audrey Technologies, Kochi',
    logo: 'assets/images/company_logos/company-logo-audrey.jpg',
    duration: 'Jul 2018 - Jan 2019',
    highlights: ['Built Android applications and delivered internal training sessions.'],
  ),
];
