import 'package:prvaapk/models/address_suggestion_model.dart';
import 'package:prvaapk/models/category_model.dart';
import 'package:prvaapk/models/comment_model.dart';
import 'package:prvaapk/models/event_model.dart';
import 'package:prvaapk/models/user_model.dart';

/// Pocetni podaci za KT2 fazu razvoja (dok se u KT3 ne poveze Node.js + MongoDB).
class MockData {
  MockData._();

  static final List<UserModel> users = [
    UserModel(
      id: 'u_admin_1',
      name: 'Marko Admin',
      email: 'admin@gradevent.rs',
      role: UserRole.admin,
      city: 'Novi Sad',
      bio: 'Administrator platforme GradEvent.',
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
    ),
    UserModel(
      id: 'u_user_1',
      name: 'Dusan Kostic',
      email: 'dusan@gradevent.rs',
      role: UserRole.user,
      city: 'Novi Sad',
      bio: 'Student FTN-a i ljubitelj lokalnih tehnoloskih i muzickih desavanja.',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    UserModel(
      id: 'u_user_2',
      name: 'Jelena Petrovic',
      email: 'jelena@gradevent.rs',
      role: UserRole.user,
      city: 'Novi Sad',
      bio: 'Organizator kulturnih radionica i izlozbi na otvorenom.',
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    UserModel(
      id: 'u_user_3',
      name: 'Nikola Jovanovic',
      email: 'nikola@gradevent.rs',
      role: UserRole.user,
      city: 'Beograd',
      bio: 'Rekreativni trkac i zaljubljenik u sport.',
      isBlocked: false,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];

  static const List<CategoryModel> categories = [
    CategoryModel(
      id: 'cat_music',
      name: 'Muzika',
      iconName: 'music_note',
      colorHex: '#EC4899',
      description: 'Koncerti, svirke i muzicki festivali',
    ),
    CategoryModel(
      id: 'cat_sport',
      name: 'Sport',
      iconName: 'sports_soccer',
      colorHex: '#16A34A',
      description: 'Trke, turniri i aktivnosti na otvorenom',
    ),
    CategoryModel(
      id: 'cat_tech',
      name: 'Tehnologija',
      iconName: 'computer',
      colorHex: '#2563EB',
      description: 'Meetup-i, radionice i hakatoni',
    ),
    CategoryModel(
      id: 'cat_culture',
      name: 'Kultura',
      iconName: 'palette',
      colorHex: '#9333EA',
      description: 'Izlozbe, pozoriste i knjizevne veceri',
    ),
    CategoryModel(
      id: 'cat_edu',
      name: 'Edukacija',
      iconName: 'school',
      colorHex: '#D97706',
      description: 'Predavanja, kursevi i studentske tribine',
    ),
    CategoryModel(
      id: 'cat_food',
      name: 'Gastro',
      iconName: 'restaurant',
      colorHex: '#EA580C',
      description: 'Sajmovi hrane, bazari i degustacije',
    ),
  ];

  static List<EventModel> getInitialEvents() {
    final now = DateTime.now();
    final todayEvening = DateTime(now.year, now.month, now.day, 19, 30);

    return [
      EventModel(
        id: 'ev_1',
        title: 'Flutter & Mobile Meetup Novi Sad',
        description:
            'Druzenje i predavanja o modernom razvoju mobilnih aplikacija u Flutteru, upravljanju stanjem pomocu Providera i povezivanju sa REST API servisima. Ulaz je slobodan uz prethodnu potvrdu dolaska.',
        categoryId: 'cat_tech',
        categoryName: 'Tehnologija',
        dateTime: todayEvening,
        address: 'Trg Dositeja Obradovica 6, FTN',
        city: 'Novi Sad',
        latitude: 45.2462,
        longitude: 19.8515,
        organizerId: 'u_user_1',
        organizerName: 'Dusan Kostic',
        imageUrl:
            'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800',
        attendeeIds: const ['u_user_1', 'u_user_2', 'u_user_3'],
        maxAttendees: 80,
        status: EventStatus.featured,
        isOutdoor: false,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      EventModel(
        id: 'ev_2',
        title: 'Akustik vece na Keju',
        description:
            'Otvoreni koncert lokalnih akusticnih bendova kod spomenika zrtvama racije. Ponesite cebence i uzivajte u zalasku sunca pored Dunava.',
        categoryId: 'cat_music',
        categoryName: 'Muzika',
        dateTime: now.add(const Duration(days: 1, hours: 3)),
        address: 'Kej zrtava racije bb',
        city: 'Novi Sad',
        latitude: 45.2528,
        longitude: 19.8529,
        organizerId: 'u_user_2',
        organizerName: 'Jelena Petrovic',
        imageUrl:
            'https://images.unsplash.com/photo-1501281668745-f7f57925c3b4?w=800',
        attendeeIds: const ['u_user_2', 'u_user_3'],
        maxAttendees: 150,
        status: EventStatus.featured,
        isOutdoor: true,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      EventModel(
        id: 'ev_3',
        title: 'Jutarnji kros kroz Limanski park',
        description:
            'Rekreativno trcanje od 5 km prilagodjeno svim nivoima kondicije. Okupljanje kod glavnog ulaza u park, obezbedjeno osvezenje na cilju.',
        categoryId: 'cat_sport',
        categoryName: 'Sport',
        dateTime: now.add(const Duration(days: 2)),
        address: 'Bulevar oslobodjenja bb, Limanski park',
        city: 'Novi Sad',
        latitude: 45.2425,
        longitude: 19.8407,
        organizerId: 'u_user_3',
        organizerName: 'Nikola Jovanovic',
        imageUrl:
            'https://images.unsplash.com/photo-1517649763962-0c623066013b?w=800',
        attendeeIds: const ['u_user_1', 'u_user_3'],
        maxAttendees: 60,
        status: EventStatus.active,
        isOutdoor: true,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      EventModel(
        id: 'ev_4',
        title: 'Izlozba savremene grafike u Kineskoj cetvrti',
        description:
            'Mladi umetnici predstavljaju seriju sito-stampe i ilustracija inspirisanih urbanom arhitekturom Novog Sada.',
        categoryId: 'cat_culture',
        categoryName: 'Kultura',
        dateTime: now.add(const Duration(days: 5)),
        address: 'Bulevar despota Stefana 5, Kreativni distrikt',
        city: 'Novi Sad',
        latitude: 45.2377,
        longitude: 19.8438,
        organizerId: 'u_user_2',
        organizerName: 'Jelena Petrovic',
        imageUrl:
            'https://images.unsplash.com/photo-1523580494863-6f3031224c94?w=800',
        attendeeIds: const ['u_user_2'],
        status: EventStatus.active,
        isOutdoor: false,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      EventModel(
        id: 'ev_5',
        title: 'Nocni bazar na Ribljoj pijaci',
        description:
            'Tradicionalni bazar malih proizvodjaca hrane, zanatskih proizvoda i rukotvorina uz DJ program i dobru atmosferu.',
        categoryId: 'cat_food',
        categoryName: 'Gastro',
        dateTime: now.add(const Duration(days: 9)),
        address: 'Trg republike 18, Riblja pijaca',
        city: 'Novi Sad',
        latitude: 45.2571,
        longitude: 19.8492,
        organizerId: 'u_user_1',
        organizerName: 'Dusan Kostic',
        imageUrl:
            'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=800',
        attendeeIds: const ['u_user_1', 'u_user_2'],
        status: EventStatus.active,
        isOutdoor: true,
        createdAt: now.subtract(const Duration(hours: 18)),
      ),
    ];
  }

  static List<CommentModel> getInitialComments() {
    final now = DateTime.now();
    return [
      CommentModel(
        id: 'c_1',
        eventId: 'ev_1',
        authorId: 'u_user_2',
        authorName: 'Jelena Petrovic',
        content: 'Odlicna tema! Da li je potrebno poneti laptop za prakticni deo?',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      CommentModel(
        id: 'c_2',
        eventId: 'ev_1',
        authorId: 'u_user_1',
        authorName: 'Dusan Kostic',
        content:
            'Pozeljno je ako zelite da pratite demo kod uzivo, ali nije obavezno.',
        createdAt: now.subtract(const Duration(hours: 2, minutes: 15)),
      ),
      CommentModel(
        id: 'c_3',
        eventId: 'ev_2',
        authorId: 'u_user_3',
        authorName: 'Nikola Jovanovic',
        content: 'Vidimo se na Keju! Nadam se lepom vremenu bez vetra.',
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
    ];
  }

  static const List<AddressSuggestion> noviSadAddresses = [
    AddressSuggestion(
      formattedAddress: 'Trg Dositeja Obradovica 6, 21000 Novi Sad, Srbija',
      street: 'Trg Dositeja Obradovica 6',
      city: 'Novi Sad',
      latitude: 45.2462,
      longitude: 19.8515,
    ),
    AddressSuggestion(
      formattedAddress: 'Trg slobode 1, 21000 Novi Sad, Srbija',
      street: 'Trg slobode 1',
      city: 'Novi Sad',
      latitude: 45.2551,
      longitude: 19.8452,
    ),
    AddressSuggestion(
      formattedAddress: 'Kej zrtava racije 12, 21000 Novi Sad, Srbija',
      street: 'Kej zrtava racije 12',
      city: 'Novi Sad',
      latitude: 45.2528,
      longitude: 19.8529,
    ),
    AddressSuggestion(
      formattedAddress: 'Bulevar oslobodjenja 119, 21000 Novi Sad, Srbija',
      street: 'Bulevar oslobodjenja 119',
      city: 'Novi Sad',
      latitude: 45.2457,
      longitude: 19.8397,
    ),
    AddressSuggestion(
      formattedAddress: 'Bulevar despota Stefana 5, 21000 Novi Sad, Srbija',
      street: 'Bulevar despota Stefana 5',
      city: 'Novi Sad',
      latitude: 45.2377,
      longitude: 19.8438,
    ),
    AddressSuggestion(
      formattedAddress: 'Knez Mihailova 22, 11000 Beograd, Srbija',
      street: 'Knez Mihailova 22',
      city: 'Beograd',
      latitude: 44.8178,
      longitude: 20.4568,
    ),
  ];
}
