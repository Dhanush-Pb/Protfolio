import 'package:flutter/material.dart';

// Headline numbers shown in the Hero and About stats. Change them here only.
const kAppsStat = 10; // shown as "10+"
const kProjectsStat = 20; // shown as "20+"

const kName = 'Dhanush PB';
const kEmail = 'dhanushpb49@gmail.com';
const kPhone = '+91 9947191878';
const kPhoneUri = 'tel:+919947191878';
const kWhatsApp = 'https://wa.me/919947191878';
const kLinkedIn = 'https://www.linkedin.com/in/dhanush-pb/';
const kGitHub = 'https://github.com/Dhanush-Pb';
const kCv =
    'https://drive.google.com/file/d/1eeLfi0a6ojXciA6YEXKKIXbcQZIm15Mx/view?usp=sharing';
const kLocation = 'Bangalore, Karnataka';
const kMap = 'https://www.google.com/maps/search/?api=1&query=Bangalore';

class Project {
  final String title, desc, platform, url, type, downloads;
  final String? liveUrl;
  final List<String> tech, features;
  final Color color;
  final IconData icon;
  final double rating;
  const Project({
    required this.title,
    required this.desc,
    required this.platform,
    required this.url,
    required this.type,
    required this.tech,
    required this.features,
    required this.color,
    required this.icon,
    this.downloads = 'N/A',
    this.rating = 0,
    this.liveUrl,
  });
  bool get isAI => tech.any((t) =>
      t.contains('AI') || t.contains('Gemini') || t.contains('Unreal'));
}

const List<Project> kProjects = [
  Project(
    title: 'The Planet Survivor',
    desc:
        'A real-time 3D survival game built entirely in Flutter. Explore an alien planet as a fully rigged, animated character, collect coins and stay alive.',
    tech: ['Flutter', 'flutter_scene', 'Dart', '3D Game'],
    color: Color(0xFF14B8A6),
    platform: 'GitHub',
    url: 'https://github.com/Dhanush-Pb/THE-PLANET-SURVIVOR',
    features: [
      'Alien-planet 3D world rendered with flutter_scene',
      'Rigged 3D character with 212 embedded animations',
      'Walk, run, jump, crouch and dodge movement system',
      'Orbit camera with rotate and zoom',
      'Coin collection and health-based survival mechanics',
      'Touch joystick for mobile, keyboard for desktop',
    ],
    type: '3D Game',
    icon: Icons.public,
  ),
  Project(
    title: 'NamoDeva',
    desc:
        'Spiritual connection platform with immersive animations, Firebase auth and an in-app 3D game built with Unreal Engine.',
    tech: ['Flutter', 'GetX', 'Firebase', 'Unreal Engine'],
    color: Color(0xFF6C63FF),
    platform: 'Google Play Store',
    url:
        'https://play.google.com/store/apps/details?id=in.example.namodeva_new_part&pcampaignid=web_share',
    features: [
      'Custom Flutter animations & immersive UI',
      'Firebase authentication & realtime database',
      'In-app gaming system powered by Unreal Engine',
      'Religious content management system',
    ],
    type: 'Professional',
    icon: Icons.temple_hindu,
    downloads: '10K+',
    rating: 4.8,
  ),
  Project(
    title: 'BedMyWay',
    desc:
        'Hotel booking platform with real-time availability, reservations, Razorpay payments and Google Maps integration.',
    tech: ['Flutter', 'Bloc', 'Firebase', 'Razorpay', 'Google Maps'],
    color: Color(0xFF00B4D8),
    platform: 'Amazon Appstore',
    url: 'https://www.amazon.com/dp/B0D9NQRBM2/ref=apps_sf_sta',
    features: [
      'Real-time messaging & booking system',
      'Razorpay payment gateway',
      'Google Maps location services',
      'Clean architecture',
    ],
    type: 'Professional',
    icon: Icons.hotel,
    downloads: '5K+',
    rating: 4.6,
  ),
  Project(
    title: 'NutriFuel',
    desc:
        'Diet & nutrition planner with offline storage, smart meal reminders and visual progress tracking.',
    tech: ['Flutter', 'Hive', 'Notifications', 'Charts'],
    color: Color(0xFF4CC9F0),
    platform: 'Amazon Appstore',
    url: 'https://www.amazon.com/Dhanush-pb-Nutri-fuel/dp/B0CW1FW5NC/',
    features: [
      'Hive local storage for offline use',
      'Smart notifications for meals',
      'Progress charts',
    ],
    type: 'Professional',
    icon: Icons.restaurant,
    downloads: '3K+',
    rating: 4.5,
  ),
  Project(
    title: 'flowing_text',
    desc:
        'Flutter package for dynamic, performant text animations with extensive styling options.',
    tech: ['Dart', 'Flutter', 'Animations', 'pub.dev'],
    color: Color(0xFF7209B7),
    platform: 'pub.dev',
    url: 'https://pub.dev/packages/flowing_text',
    features: [
      'Customizable text animations',
      'Smooth performance',
      'Easy integration & docs',
    ],
    type: 'Open Source',
    icon: Icons.text_fields,
    downloads: '1K+',
    rating: 4.9,
  ),
  Project(
    title: 'flutter_falling_items',
    desc:
        'Falling-effects package: rain, snow, confetti with a performance-optimised particle system.',
    tech: ['Dart', 'Flutter', 'Particles', 'Animations'],
    color: Color(0xFF3A0CA3),
    platform: 'pub.dev',
    url: 'https://pub.dev/packages/flutter_falling_items',
    features: [
      'Rain, snow & confetti effects',
      'Optimised particle system',
      'Customizable movement patterns',
    ],
    type: 'Open Source',
    icon: Icons.grain,
    downloads: '800+',
    rating: 4.7,
  ),
  Project(
    title: 'Lumiconvo',
    desc:
        'AI chatbot web app powered by Gemini with a sleek glassmorphism UI and responsive layout.',
    tech: ['Flutter', 'Gemini AI', 'Web', 'Firebase'],
    color: Color(0xFF4361EE),
    platform: 'Web App',
    url: 'https://github.com/Dhanush-Pb/Lumiconvo_AI_app',
    liveUrl: 'https://lumiconvo-9ced5.web.app/',
    features: [
      'Gemini AI for smart responses',
      'Glassy blur UI',
      'Real-time chat',
      'Responsive on all devices',
    ],
    type: 'Mini Projects',
    icon: Icons.psychology,
    rating: 4.4,
  ),
  Project(
    title: 'Tech Hub',
    desc:
        'Full-stack app with a Node.js + MongoDB backend and a modern Flutter UI.',
    tech: ['Flutter', 'Node.js', 'MongoDB', 'REST API'],
    color: Color(0xFF2ECC71),
    platform: 'GitHub',
    url: 'https://github.com/Dhanush-Pb/Tech-app-Nodejs-mongodb',
    features: [
      'Node.js & MongoDB backend',
      'RESTful API design',
      'Scalable database design',
    ],
    type: 'Mini Projects',
    icon: Icons.developer_mode,
    rating: 4.3,
  ),
  Project(
    title: 'SkyCast',
    desc:
        'Real-time weather app built with BLoC and a Weather REST API, with location-based forecasts.',
    tech: ['Flutter', 'BLoC', 'Weather API', 'Location'],
    color: Color(0xFF3498DB),
    platform: 'GitHub',
    url: 'https://github.com/Dhanush-Pb/Weather-_appliaction_bloc',
    features: [
      'Live weather & forecasts',
      'BLoC state management',
      'Location-based data',
    ],
    type: 'Mini Projects',
    icon: Icons.wb_sunny,
    rating: 4.2,
  ),
  Project(
    title: 'Netflix Clone',
    desc:
        'Streaming UI clone using TMDb REST services, video playback, search and recommendations.',
    tech: ['Flutter', 'TMDb API', 'REST', 'Video Player'],
    color: Color(0xFFE74C3C),
    platform: 'GitHub',
    url: 'https://github.com/Dhanush-Pb/netflix_clone',
    features: [
      'TMDb API integration',
      'Video streaming',
      'Search & recommendations',
    ],
    type: 'Mini Projects',
    icon: Icons.movie,
    rating: 4.5,
  ),
  Project(
    title: 'Student Manager',
    desc: 'Student management app using GetX and a Hive database with full CRUD.',
    tech: ['Flutter', 'GetX', 'Hive', 'CRUD'],
    color: Color(0xFF9B59B6),
    platform: 'GitHub',
    url: 'https://github.com/Dhanush-Pb/Getx-studentapap',
    features: ['GetX state management', 'Hive database', 'Complete CRUD'],
    type: 'Mini Projects',
    icon: Icons.school,
    rating: 4.1,
  ),
  Project(
    title: 'Todo Manager',
    desc: 'Task manager built with Provider and SQLite for reliable persistence.',
    tech: ['Flutter', 'Provider', 'SQLite'],
    color: Color(0xFFF39C12),
    platform: 'GitHub',
    url: 'https://github.com/Dhanush-Pb/provider-tudu',
    features: ['Provider pattern', 'SQLite persistence', 'Categories & filters'],
    type: 'Mini Projects',
    icon: Icons.task_alt,
    rating: 4.0,
  ),
  Project(
    title: 'HandGesture AI',
    desc:
        'Real-time hand gesture recognition using computer vision and machine learning to control actions with just your hand.',
    tech: ['Python', 'OpenCV', 'AI / ML', 'Computer Vision'],
    color: Color(0xFFFF6B9D),
    platform: 'GitHub',
    url: 'https://github.com/Dhanush-Pb/HandGestureAI-ML',
    features: [
      'Real-time hand tracking from camera feed',
      'ML-based gesture classification',
      'Gesture-to-action mapping',
    ],
    type: 'Mini Projects',
    icon: Icons.back_hand,
  ),
];

class Skill {
  final String name;
  final double level; // 0..1 -> Expert >= .92, Advanced >= .85, else Proficient
  const Skill(this.name, this.level);
}

class SkillGroup {
  final String name, blurb;
  final IconData icon;
  final Color color;
  final List<Skill> skills;
  const SkillGroup(this.name, this.blurb, this.icon, this.color, this.skills);
}

const List<SkillGroup> kSkillGroups = [
  SkillGroup(
    'Mobile & Full-Stack',
    'Production apps shipped to Google Play and the Amazon Appstore.',
    Icons.phone_android_rounded,
    C0.cyan,
    [
      Skill('Flutter & Dart', .97),
      Skill('State Management (GetX / BLoC / Provider)', .93),
      Skill('Firebase & REST APIs', .90),
      Skill('Local Databases (Hive / SQLite)', .88),
      Skill('Node.js & MongoDB', .86),
    ],
  ),
  SkillGroup(
    'AI & Machine Learning',
    'Python, TensorFlow and Keras models, from training to app integration.',
    Icons.psychology_rounded,
    C0.primary,
    [
      Skill('Python', .92),
      Skill('TensorFlow', .90),
      Skill('Keras', .90),
      Skill('LLM Integration (Gemini)', .90),
      Skill('Model Training & Evaluation', .87),
    ],
  ),
  SkillGroup(
    '3D & Rendering',
    'Real-time 3D rendering and interactive 3D experiences in Flutter.',
    Icons.view_in_ar_rounded,
    C0.pink,
    [
      Skill('Flutter Scene (3D)', .90),
      Skill('Real-time 3D Rendering', .90),
      Skill('Interactive 3D UI', .88),
      Skill('Unreal Engine (Blueprints)', .85),
    ],
  ),
];

const kSphereTags = [
  'Flutter', 'Dart', 'Python', 'TensorFlow', 'Keras', 'AI / ML', 'Gemini',
  'LLMs', 'Flutter Scene', '3D Rendering', 'Unreal Engine', 'Firebase',
  'GetX', 'BLoC', 'Provider', 'Node.js', 'MongoDB', 'REST APIs', 'Hive',
  'SQLite', 'Razorpay', 'Google Maps', 'Clean Architecture', 'Git',
];

class Building {
  final String title, desc;
  final IconData icon;
  final Color color;
  const Building(this.title, this.desc, this.icon, this.color);
}

const List<Building> kBuilding = [
  Building('Flutter Mobile App Development',
      'Production-grade Flutter apps for Android and iOS: clean architecture, smooth animation, published on Google Play and the Amazon Appstore.',
      Icons.phone_android_rounded, C0.cyan),
  Building('AI / ML Engineering',
      'Python, TensorFlow and Keras models trained, evaluated and shipped inside apps.',
      Icons.psychology_rounded, C0.primary),
  Building('3D Rendering in Flutter',
      'Real-time 3D scenes and interactive experiences built with Flutter Scene.',
      Icons.view_in_ar_rounded, C0.pink),
  Building('LLM-Powered Products',
      'Gemini-driven assistants and chat experiences, like Lumiconvo.',
      Icons.smart_toy_rounded, Color(0xFF4ADE80)),
];

// tiny const colour holder so data.dart does not import theme.dart
class C0 {
  static const primary = Color(0xFF6C63FF);
  static const cyan = Color(0xFF00D4FF);
  static const pink = Color(0xFFFF6B9D);
}