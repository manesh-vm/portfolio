import 'package:portfolio/data/models/models.dart';

/// Projects in display order. `key` is the `/p/:project` slug.
const List<ProjectItem> projectsContent = [
  ProjectItem(
    key: 'bayaan',
    title: 'Bayaan',
    icon: 'assets/images/projects/project-bayaan-app.webp',
    platform: 'Mobile',
    description:
        'Built and maintained enterprise mobile applications with offline-first architecture, implementing ArcGIS geospatial visualizations, role-based access to restricted datasets, and analytics dashboards (Tableau).',
    tags: {
      'Key Capabilities': [
        'Offline-first',
        'ArcGIS Geospatial Visualizations',
        'Role-based Access',
        'Analytics Dashboards (Tableau)',
      ],
      'Tech Stack': ['Flutter (Android, iOS)', 'Dart'],
    },
    screenshots: [
      'assets/images/projects/screenshots/bayaan-1.webp',
      'assets/images/projects/screenshots/bayaan-2.webp',
      'assets/images/projects/screenshots/bayaan-3.webp',
      'assets/images/projects/screenshots/bayaan-4.webp',
      'assets/images/projects/screenshots/bayaan-5.webp',
    ],
    links: [
      (
        store: 'App store',
        assetIcon: 'assets/images/stores/store-appstore.webp',
        link: 'https://apps.apple.com/us/app/bayaan-app/id6499339305',
      ),
      (
        store: 'Play store',
        assetIcon: 'assets/images/stores/store-play.webp',
        link: 'https://play.google.com/store/apps/details?id=ae.gov.scad.bayaan.open',
      ),
    ],
  ),
  ProjectItem(
    key: 'beinex-engage',
    title: 'Beinex Engage',
    icon: 'assets/images/projects/project-beinex-time.webp',
    platform: 'Desktop',
    description:
        'Developed a cross-platform desktop app for tracking system usage and user activity, using clean architecture and Drift for reliable data persistence. Used internally for productivity insights.',
    tags: {
      'Key Capabilities': [
        'System Usage Tracking',
        'User Activity Logging',
        'Local Data Persistence',
        'Clean Architecture',
      ],
      'Tech Stack': ['Flutter (Desktop)', 'Dart', 'Drift (SQLite ORM)'],
    },
    screenshots: [
      'assets/images/projects/screenshots/beinex-time-1.jpg',
      'assets/images/projects/screenshots/beinex-time-2.jpg',
      'assets/images/projects/screenshots/beinex-time-3.jpg',
      'assets/images/projects/screenshots/beinex-time-4.jpg',
    ],
    links: [
      (
        store: 'Mac app store',
        assetIcon: 'assets/images/stores/store-appstore.webp',
        link: 'https://apps.apple.com/in/app/beinex-time/id6746720808',
      ),
      (
        store: 'Microsoft store',
        assetIcon: 'assets/images/stores/store-microsoft.webp',
        link: 'https://apps.microsoft.com/detail/9ngnvc87r4bh',
      ),
      (
        store: 'Snap store',
        assetIcon: 'assets/images/stores/store-snap.webp',
        link: 'https://snapcraft.io/beinex-time',
      ),
    ],
  ),
  ProjectItem(
    key: 'g-health',
    title: 'G-Health',
    icon: 'assets/images/projects/project-g-health.webp',
    platform: 'Mobile',
    description:
        'Healthcare patient app (10K+ downloads) enabling patients to manage family health records, book appointments, view lab results and discharge summaries, receive prescription reminders, and pay for prescriptions.',
    tags: {
      'Key Capabilities': [
        'Family Health Records',
        'Appointment Booking',
        'Lab Results & Summaries',
        'Prescription Reminders & Payments',
      ],
      'Tech Stack': ['Flutter (Android, iOS)', 'Dart', 'REST APIs'],
    },
    screenshots: [
      'assets/images/projects/screenshots/g-health-1.webp',
      'assets/images/projects/screenshots/g-health-2.webp',
      'assets/images/projects/screenshots/g-health-3.webp',
      'assets/images/projects/screenshots/g-health-4.webp',
    ],
    links: [
      (
        store: 'Play store',
        assetIcon: 'assets/images/stores/store-play.webp',
        link: 'https://play.google.com/store/apps/details?id=com.grapeshms.patient_app',
      ),
    ],
  ),
  ProjectItem(
    key: 'bsa',
    title: 'BSA-Pro',
    icon: 'assets/images/projects/project-bsa.webp',
    platform: 'Mobile',
    description:
        'Patient-care app giving nurses and doctors bedside access to patient vitals, drug charts, clinical notes, surgery information, intake-output charts, and diagnostic results across 100+ hospitals.',
    tags: {
      'Key Capabilities': [
        'Patient Vitals & Drug Charts',
        'Clinical Notes',
        'Surgery & Diagnostic Info',
        'Intake-Output Charts',
      ],
      'Tech Stack': ['Native Android', 'ASP.NET Core SignalR', 'REST APIs'],
    },
    screenshots: [
      'assets/images/projects/screenshots/bsa-1.webp',
      'assets/images/projects/screenshots/bsa-2.webp',
      'assets/images/projects/screenshots/bsa-3.webp',
      'assets/images/projects/screenshots/bsa-4.webp',
      'assets/images/projects/screenshots/bsa-5.webp',
      'assets/images/projects/screenshots/bsa-6.webp',
      'assets/images/projects/screenshots/bsa-7.webp',
    ],
    links: [
      (
        store: 'Play store',
        assetIcon: 'assets/images/stores/store-play.webp',
        link: 'https://play.google.com/store/apps/details?id=com.grapeshms.bedsideassistant.pro',
      ),
    ],
  ),
  ProjectItem(
    key: 'mis-live',
    title: 'Grapes MIS Live',
    icon: 'assets/images/projects/project-mis-live.webp',
    platform: 'Mobile',
    description:
        'Hospital management dashboard providing real-time visibility into bed occupancy, revenue, OP/IP status, and purchase and bill-cancellation approvals.',
    tags: {
      'Key Capabilities': [
        'Bed Occupancy & Revenue',
        'OP/IP Status',
        'Purchase Approvals',
        'Bill-Cancellation Approvals',
      ],
      'Tech Stack': ['Flutter', 'Dart', 'REST APIs'],
    },
    screenshots: [
      'assets/images/projects/screenshots/mis-live-1.webp',
      'assets/images/projects/screenshots/mis-live-2.webp',
      'assets/images/projects/screenshots/mis-live-3.webp',
    ],
    links: [
      (
        store: 'Play store',
        assetIcon: 'assets/images/stores/store-play.webp',
        link: 'https://play.google.com/store/apps/details?id=com.grapeshms.grapesmislive',
      ),
    ],
  ),
  ProjectItem(
    key: 'tamm',
    title: 'International Patient Care Services',
    icon: 'assets/images/projects/project-tamm.webp',
    platform: 'Web',
    description:
        'Developed Node.js APIs and delivered key patient-care services in the TAMM Portal for a UAE government entity, enhancing healthcare accessibility and efficiency.',
    tags: {
      'Key Capabilities': ['Patient Care Journey', 'Healthcare Coordination', 'Government Services'],
      'Tech Stack': ['JavaScript', 'Node.js'],
    },
    screenshots: ['assets/images/projects/screenshots/tamm-1.webp'],
    links: [
      (
        store: 'Visit site',
        link: 'https://www.tamm.abudhabi/journeys/international-patient-care-services/',
        assetIcon: null,
      ),
    ],
  ),
  ProjectItem(
    key: 'portfolio',
    title: 'Portfolio Website',
    icon: 'assets/images/app_icons/app-icon-portfolio.png',
    platform: 'Web',
    description:
        'Designed and deployed a production-ready Web portfolio showcasing projects and skills, with optimized build size, high performance, and smooth, responsive navigation.',
    tags: {
      'Key Focus': ['Performance Optimization', 'Build Size Optimization', 'Responsive Navigation', 'Clean UI'],
      'Tech Stack': ['Flutter (Web)', 'Dart'],
    },
    screenshots: [
      'assets/images/projects/screenshots/portfolio-1.webp',
      'assets/images/projects/screenshots/portfolio-2.webp',
    ],
    links: [(store: 'Visit site', link: 'https://portfolio.weyem.in', assetIcon: null)],
  ),
];
