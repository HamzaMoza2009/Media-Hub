import 'models.dart';

/// The prototype's seed data, item for item, from `js/data.js`.
class Seed {
  static const List<Person> people = [
    Person(id: 'maha', name: 'Miss Maha Hassan', role: 'admin', team: 'all', title: 'Media Program Director', color: '#ff5a2e', initials: 'MH'),
    Person(id: 'omar', name: 'Omar Khaled', role: 'lead', team: 'design', title: 'Graphic Design Lead', color: '#e0592f', initials: 'OK'),
    Person(id: 'nour', name: 'Nour Adel', role: 'lead', team: 'photo', title: 'Photography Lead', color: '#3f7fd6', initials: 'NA'),
    Person(id: 'youssef', name: 'Youssef Tarek', role: 'lead', team: 'edit', title: 'Editing Lead', color: '#7c5cd6', initials: 'YT'),
    Person(id: 'salma', name: 'Salma Tamer', role: 'member', team: 'design', title: 'Graphic Designer', color: '#c14a86', initials: 'ST'),
    Person(id: 'ali', name: 'Ali Mansour', role: 'member', team: 'photo', title: 'Photographer', color: '#2f8f7a', initials: 'AM'),
    Person(id: 'jana', name: 'Jana Farouk', role: 'member', team: 'edit', title: 'Video Editor', color: '#b98a2e', initials: 'JF'),
    Person(id: 'ziad', name: 'Ziad Samir', role: 'member', team: 'design', title: 'Graphic Designer', color: '#4a6bd1', initials: 'ZS'),
    Person(id: 'mariam', name: 'Mariam Fouad', role: 'member', team: 'photo', title: 'Photographer', color: '#a1543f', initials: 'MF'),
    Person(id: 'kareem', name: 'Kareem Nabil', role: 'member', team: 'edit', title: 'Video Editor', color: '#5c8a3f', initials: 'KN'),
    Person(id: 'hamza', name: 'Hamza Moustafa', role: 'guest', team: 'none', title: 'Grade 12 · Guest', color: '#6b7280', initials: 'HM'),
    Person(id: 'laila', name: 'Laila Ibrahim', role: 'guest', team: 'none', title: 'Grade 11 · Guest', color: '#8b6f9e', initials: 'LI'),
  ];

  static const Map<String, Team> teams = {
    'design': Team(id: 'design', name: 'Graphic Design', lead: 'omar'),
    'photo': Team(id: 'photo', name: 'Photography', lead: 'nour'),
    'edit': Team(id: 'edit', name: 'Editing', lead: 'youssef'),
  };

  static const Map<String, List<String>> avatars = {
    'maha': ['#ff5a2e', '#8e2408'],
    'omar': ['#e0592f', '#7a2a12'],
    'nour': ['#3f7fd6', '#1d3d70'],
    'youssef': ['#7c5cd6', '#3b2a70'],
    'salma': ['#c14a86', '#6b2249'],
    'ali': ['#2f8f7a', '#154a3f'],
    'jana': ['#b98a2e', '#5e4413'],
    'ziad': ['#4a6bd1', '#22336b'],
    'mariam': ['#a1543f', '#4f2418'],
    'kareem': ['#5c8a3f', '#2c441c'],
    'hamza': ['#6b7280', '#2f333a'],
    'laila': ['#8b6f9e', '#43304f'],
  };

  static const Map<String, String> durations = {
    't1': '00:42',
    't2': '01:28',
    't3': '00:18',
    't4': '00:12',
    't5': '00:08',
    't6': '00:22',
    't9': '00:14',
    't10': '00:06',
  };

  /// The seed tasks, with every tree's subtasks expanded into real tasks of
  /// their own: they are claimable work in the pool, and each one carries the
  /// tree it belongs to and its position in it.
  static List<Task> tasks() {
    final out = _tasks();
    for (final p in List<Task>.of(out)) {
      if (!p.isTree) continue;
      for (var i = 0; i < p.subtasks.length; i++) {
        final s = p.subtasks[i];
        out.add(
          Task(
            id: '${p.id}-${s.id}',
            type: 'normal',
            team: _teamOf(s.assignee, p.team),
            title: s.title,
            desc: p.title,
            assignee: s.assignee.isEmpty ? null : s.assignee,
            status: s.status,
            leaderStatus: s.status == 'review'
                ? 'pending'
                : (s.status == 'done' ? 'approved' : 'none'),
            priority: p.priority,
            deadline: p.deadline,
            due: p.due,
            image: null,
            subtasks: const [],
            attachments: const [],
            comments: const [],
            parentId: p.id,
            treePos: i + 1,
          ),
        );
      }
    }
    return out;
  }

  static String _teamOf(String who, String fallback) {
    for (final p in people) {
      if (p.id == who && p.team != 'all' && p.team != 'none') return p.team;
    }
    return fallback;
  }

  static List<Task> _tasks() => [
        Task(
          id: 't1',
          type: 'tree',
          team: 'design',
          title: 'Sports Day 2026 — full coverage',
          desc: 'End-to-end coverage for the school sports day: photo, edit and design deliverables. Parent pack goes out Monday.',
          assignee: 'omar',
          status: 'progress',
          priority: 'high',
          deadline: 'Mon 21 Dec',
          due: '2026-12-21',
          image: 'assets/img/shoot-track.jpg',
          subtasks: [
            Subtask(id: 's1', title: 'Shot list + run of show', assignee: 'nour', status: 'done'),
            Subtask(id: 's2', title: 'Opening ceremony coverage', assignee: 'ali', status: 'done'),
            Subtask(id: 's3', title: 'Track + field photo set', assignee: 'mariam', status: 'done'),
            Subtask(id: 's4', title: 'Cull and grade 300 photos', assignee: 'ali', status: 'progress'),
            Subtask(id: 's5', title: '60-second highlight reel', assignee: 'jana', status: 'progress'),
            Subtask(id: 's6', title: 'Medal ceremony backdrop', assignee: 'salma', status: 'review'),
            Subtask(id: 's7', title: 'Recap carousel for Instagram', assignee: 'ziad', status: 'progress'),
          ],
          attachments: const [
            Attachment(name: 'run-of-show.pdf', type: 'file'),
            Attachment(name: 'track-heat-04.jpg', type: 'img', src: 'assets/img/shoot-track.jpg'),
            Attachment(name: 'ceremony-wide.jpg', type: 'img', src: 'assets/img/shoot-basketball.jpg'),
          ],
          comments: const [
            Comment(who: 'nour', when: '2h ago', text: 'Photo set is uploading to the library now, 214 frames kept.'),
            Comment(who: 'omar', when: '1h ago', text: 'Carousel can start once the grade is done. Ziad, use the track hero as cover.'),
          ],
        ),
        Task(
          id: 't2',
          type: 'tree',
          team: 'edit',
          title: 'Winter concert recap video',
          desc: 'Three-camera cut of the winter concert, 90 seconds for the school channel plus a 30-second cutdown.',
          assignee: 'youssef',
          status: 'progress',
          priority: 'high',
          deadline: 'Wed 23 Dec',
          due: '2026-12-23',
          image: 'assets/img/shoot-concert.jpg',
          subtasks: [
            Subtask(id: 's1', title: 'Sync three camera angles', assignee: 'youssef', status: 'done'),
            Subtask(id: 's2', title: 'Select music bed', assignee: 'kareem', status: 'done'),
            Subtask(id: 's3', title: 'Rough cut, 90 seconds', assignee: 'jana', status: 'progress'),
            Subtask(id: 's4', title: 'Colour grade + titles', assignee: 'kareem', status: 'progress'),
            Subtask(id: 's5', title: '30-second vertical cutdown', assignee: 'jana', status: 'progress'),
          ],
          attachments: const [
            Attachment(name: 'concert-cam-a.mov', type: 'file'),
            Attachment(name: 'stage-lights.jpg', type: 'img', src: 'assets/img/shoot-concert.jpg'),
          ],
          comments: const [
            Comment(who: 'youssef', when: 'Yesterday', text: 'Cam B drifts after the interval, I patched it with a speed ramp.'),
          ],
        ),
        Task(
          id: 't3',
          type: 'tree',
          team: 'photo',
          title: 'Basketball semifinal — gallery',
          desc: 'Match gallery for the school site, 40 selects minimum, delivered the same evening.',
          assignee: 'nour',
          status: 'review',
          priority: 'medium',
          deadline: 'Today',
          due: '2026-12-18',
          image: 'assets/img/shoot-basketball.jpg',
          subtasks: [
            Subtask(id: 's1', title: 'Courtside set, first half', assignee: 'ali', status: 'done'),
            Subtask(id: 's2', title: 'Courtside set, second half', assignee: 'mariam', status: 'done'),
            Subtask(id: 's3', title: 'Select and caption 40 frames', assignee: 'nour', status: 'review'),
            Subtask(id: 's4', title: 'Publish gallery to site', assignee: 'nour', status: 'progress'),
          ],
          attachments: const [
            Attachment(name: 'hoop-sequence.jpg', type: 'img', src: 'assets/img/shoot-basketball.jpg', size: '6.2 MB'),
            Attachment(name: 'gallery-captions.docx', type: 'file', size: '48 KB'),
          ],
          comments: const [
            Comment(who: 'mariam', when: '3h ago', text: 'Second half set is in, the dunk frame is at 18:42.'),
          ],
          teams: const ['photo', 'edit'],
        ),
        Task(
          id: 't4',
          type: 'normal',
          team: 'design',
          title: 'Instagram carousel — semifinal result',
          desc: 'Five-slide result post with the final score and two photo selects.',
          assignee: 'ziad',
          status: 'review',
          priority: 'high',
          deadline: 'Today',
          due: '2026-12-18',
          image: 'assets/img/shoot-basketball.jpg',
          subtasks: const [],
          attachments: const [
            Attachment(name: 'carousel-v2.png', type: 'img', src: 'assets/img/asset-brand.jpg', size: '2.4 MB'),
          ],
          comments: const [
            Comment(who: 'omar', when: '40m ago', text: 'Slide 3 headline is too tight, give it 8px more breathing room.'),
          ],
          teams: const ['design', 'photo'],
          leaderId: 'omar',
          memberId: 'ziad',
          leaderStatus: 'pending',
          versions: 2,
          submitted: 'Today 11:05',
          memberNote: 'Slide 3 headline has 8px more room now and the score lockup is rebuilt on the grid.',
        ),
        Task(
          id: 't5',
          type: 'normal',
          team: 'design',
          title: 'Team portrait retouch — batch 2',
          desc: 'Skin cleanup and background tidy for the 12 staff portraits shot in the studio.',
          assignee: 'salma',
          status: 'review',
          priority: 'medium',
          deadline: 'Sat 19 Dec',
          due: '2026-12-19',
          image: 'assets/img/shoot-portrait.jpg',
          subtasks: const [],
          attachments: const [
            Attachment(name: 'portrait-raw-08.jpg', type: 'img', src: 'assets/img/shoot-portrait.jpg', size: '8.4 MB'),
            Attachment(name: 'retouch-notes.docx', type: 'file', size: '36 KB'),
          ],
          comments: const [
            Comment(who: 'salma', when: '2h ago', text: 'Batch 2 is exported, the green cast on 07 and 11 is pulled back.'),
          ],
          teams: const ['design'],
          leaderId: 'omar',
          memberId: 'salma',
          leaderStatus: 'approved',
          finalStatus: 'awaiting',
          versions: 1,
          submitted: 'Today 14:20',
          memberNote: 'Twelve portraits cleaned up, backgrounds tidied and every frame exported at 3:2. Two of them had a green cast from the studio light that I pulled back.',
          leaderNote: 'Skin work is even across the set and the backgrounds are clean. Nothing to re-shoot. Ready for Miss Maha.',
        ),
        Task(
          id: 't6',
          type: 'normal',
          team: 'photo',
          title: 'Book fair — opening hour shoot',
          desc: 'Library hall, 07:30 call time. Sponsor banner must be in frame.',
          assignee: 'mariam',
          status: 'progress',
          priority: 'medium',
          deadline: 'Sun 20 Dec',
          due: '2026-12-20',
          image: 'assets/img/shoot-bookfair.jpg',
          subtasks: const [],
          attachments: const [Attachment(name: 'bookfair-brief.pdf', type: 'file')],
          comments: const [],
        ),
        Task(
          id: 't7',
          type: 'normal',
          team: 'edit',
          title: 'Archive October footage to school server',
          desc: 'Move raw footage off the shoot cards and into /media-archive/2026-10.',
          assignee: 'kareem',
          status: 'progress',
          priority: 'low',
          deadline: 'Overdue 2d',
          due: '2026-12-16',
          image: null,
          subtasks: const [],
          attachments: const [],
          comments: const [],
        ),
        Task(
          id: 't8',
          type: 'normal',
          team: 'design',
          title: 'Refresh logo pack in the library',
          desc: 'Export SVG + PNG for the new crest, replace the 2024 pack.',
          assignee: 'omar',
          status: 'done',
          priority: 'low',
          deadline: 'Done 16 Dec',
          due: '2026-12-16',
          image: 'assets/img/asset-brand.jpg',
          subtasks: const [],
          attachments: const [Attachment(name: 'crest-pack.zip', type: 'file')],
          comments: const [],
        ),
        Task(
          id: 't9',
          type: 'normal',
          team: 'photo',
          title: 'Backdrop + lighting test for awards night',
          desc: 'Two-light setup test in the hall before the crew call.',
          assignee: 'ali',
          status: 'progress',
          priority: 'high',
          deadline: 'Overdue 1d',
          due: '2026-12-17',
          image: 'assets/img/shoot-portrait.jpg',
          subtasks: const [],
          attachments: const [],
          comments: const [],
        ),
        Task(
          id: 't10',
          type: 'normal',
          team: 'design',
          title: 'Book fair poster — A3 print',
          desc: 'Print-ready A3 poster for the library hall entrance. Sponsor logo bottom right.',
          assignee: 'salma',
          status: 'progress',
          priority: 'high',
          deadline: 'Overdue 1d',
          due: '2026-12-17',
          image: 'assets/img/asset-brand.jpg',
          subtasks: const [],
          attachments: const [
            Attachment(name: 'poster-draft-a3.png', type: 'img', src: 'assets/img/asset-brand.jpg'),
          ],
          comments: const [
            Comment(who: 'omar', when: 'Yesterday', text: 'Sponsor logo needs 5mm clear space, then it can go to print.'),
          ],
        ),
        Task(
          id: 't11',
          type: 'normal',
          team: 'design',
          title: 'Winter concert poster',
          desc: 'A3 poster and story version for the concert.',
          assignee: 'omar',
          status: 'done',
          priority: 'medium',
          deadline: 'Done 15 Dec',
          due: '2026-12-15',
          image: 'assets/img/shoot-concert.jpg',
          subtasks: const [],
          attachments: const [Attachment(name: 'concert-poster.pdf', type: 'file')],
          comments: const [],
        ),
        Task(
          id: 't12',
          type: 'normal',
          team: 'photo',
          title: 'Staff portraits — batch 1',
          desc: 'Twelve staff portraits, studio setup in the library.',
          assignee: 'mariam',
          status: 'done',
          priority: 'medium',
          deadline: 'Done 16 Dec',
          due: '2026-12-16',
          image: 'assets/img/shoot-portrait.jpg',
          subtasks: const [],
          attachments: const [
            Attachment(name: 'staff-01.jpg', type: 'img', src: 'assets/img/shoot-portrait.jpg'),
          ],
          comments: const [],
        ),
        Task(
          id: 't13',
          type: 'normal',
          team: 'edit',
          title: 'Book fair teaser — 15s',
          desc: 'Vertical teaser for the book fair announcement.',
          assignee: 'kareem',
          status: 'done',
          priority: 'low',
          deadline: 'Done 15 Dec',
          due: '2026-12-15',
          image: 'assets/img/shoot-bookfair.jpg',
          subtasks: const [],
          attachments: const [],
          comments: const [],
        ),
        Task(
          id: 't14',
          type: 'normal',
          team: 'design',
          title: 'Instagram highlight covers',
          desc: 'Six highlight covers matching the new crest.',
          assignee: 'ziad',
          status: 'done',
          priority: 'low',
          deadline: 'Done 14 Dec',
          due: '2026-12-14',
          image: 'assets/img/asset-brand.jpg',
          subtasks: const [],
          attachments: const [],
          comments: const [],
        ),
        Task(
          id: 't15',
          type: 'normal',
          team: 'design',
          title: 'Awards night — floor plan graphic',
          desc: 'Simple floor plan for the awards hall: stage, seating rows and the photo corner. A2, print ready.',
          assignee: null,
          status: 'progress',
          priority: 'medium',
          deadline: 'Wed 23 Dec',
          due: '2026-12-23',
          image: 'assets/img/asset-gallery.jpg',
          subtasks: const [],
          attachments: const [],
          comments: const [],
        ),
        Task(
          id: 't16',
          type: 'normal',
          team: 'edit',
          title: 'Winter fair — 30 second reel',
          desc: 'Vertical cut for the school account. Use the fair footage from Jana, keep it under 30 seconds.',
          assignee: null,
          status: 'progress',
          priority: 'medium',
          deadline: 'Thu 24 Dec',
          due: '2026-12-24',
          image: 'assets/img/shoot-concert.jpg',
          subtasks: const [],
          attachments: const [],
          comments: const [],
        ),
        Task(
          id: 't17',
          type: 'normal',
          team: 'photo',
          title: 'Staff portraits — reshoot list',
          desc: 'Four staff members missed the first session. Book the studio for an hour and shoot clean headshots.',
          assignee: null,
          status: 'progress',
          priority: 'low',
          deadline: 'Mon 28 Dec',
          due: '2026-12-28',
          image: 'assets/img/shoot-portrait.jpg',
          subtasks: const [],
          attachments: const [],
          comments: const [],
        ),
      ];

  static const List<AssetItem> library = [
    AssetItem(id: 'a1', name: 'Crest — primary lockup', cat: 'Brand', type: 'img', kind: 'SVG · PNG', size: '2.4 MB', img: 'assets/img/asset-brand.jpg', updated: 'Updated 2d ago'),
    AssetItem(id: 'a2', name: 'Channel intro — 5s', cat: 'Intros', type: 'vid', kind: 'MP4 · 1080p', size: '48 MB', img: 'assets/img/asset-intro.jpg', updated: 'Updated 5d ago'),
    AssetItem(id: 'a3', name: 'Lower thirds pack', cat: 'Templates', type: 'fil', kind: 'AEP · PRPROJ', size: '112 MB', img: 'assets/img/asset-gallery.jpg', updated: 'Updated 1w ago'),
    AssetItem(id: 'a4', name: 'School LUT — warm', cat: 'Colour', type: 'fil', kind: 'CUBE', size: '12 MB', img: 'assets/img/shoot-concert.jpg', updated: 'Updated 1w ago'),
    AssetItem(id: 'a5', name: 'Event poster template', cat: 'Templates', type: 'img', kind: 'PSD', size: '86 MB', img: 'assets/img/shoot-track.jpg', updated: 'Updated 2w ago'),
    AssetItem(id: 'a6', name: 'Photo delivery checklist', cat: 'Docs', type: 'fil', kind: 'PDF', size: '0.4 MB', img: 'assets/img/shoot-basketball.jpg', updated: 'Updated 3w ago'),
  ];

  static const List<DriveFile> drive = [
    DriveFile(id: 'd1', name: 'Sports day — selects', kind: 'JPG', size: '312 MB', by: 'ali', when: '2h ago', folder: 'Sports day', img: 'assets/img/shoot-track.jpg'),
    DriveFile(id: 'd2', name: 'Sports day — master edit', kind: 'MP4', size: '1.8 GB', by: 'jana', when: '3h ago', folder: 'Sports day', img: 'assets/img/shoot-concert.jpg'),
    DriveFile(id: 'd3', name: 'Winter concert — multicam', kind: 'PRPROJ', size: '740 MB', by: 'kareem', when: 'yesterday', folder: 'Winter concert', img: 'assets/img/shoot-concert.jpg'),
    DriveFile(id: 'd4', name: 'Team portraits — batch 2', kind: 'JPG', size: '188 MB', by: 'mariam', when: 'yesterday', folder: 'Portraits', img: 'assets/img/shoot-portrait.jpg'),
    DriveFile(id: 'd5', name: 'Semi-final — courtside set', kind: 'JPG', size: '96 MB', by: 'nour', when: '2d ago', folder: 'Basketball', img: 'assets/img/shoot-basketball.jpg'),
    DriveFile(id: 'd6', name: 'Book fair — wide shots', kind: 'JPG', size: '54 MB', by: 'ali', when: '4d ago', folder: 'Book fair', img: 'assets/img/shoot-bookfair.jpg'),
    DriveFile(id: 'd7', name: 'Poster exports — A3 print', kind: 'PDF', size: '28 MB', by: 'omar', when: '5d ago', folder: 'Print', img: 'assets/img/asset-gallery.jpg'),
    DriveFile(id: 'd8', name: 'Interview audio — raw', kind: 'WAV', size: '420 MB', by: 'jana', when: '1w ago', folder: 'Audio', img: 'assets/img/asset-intro.jpg'),
  ];

  static const Course course = Course(
    title: 'Media Team Foundations',
    blurb: 'Six short modules on how the team shoots, edits and ships. Finish them and the application opens.',
    modules: [
      CourseModule(n: 1, title: 'How the media team works', meta: 'Video · 6 min', done: true),
      CourseModule(n: 2, title: 'Framing and exposure basics', meta: 'Video · 11 min', done: true),
      CourseModule(n: 3, title: 'Shooting for the edit', meta: 'Video · 9 min', done: true),
      CourseModule(n: 4, title: 'Editing: assembly to first cut', meta: 'Video · 14 min', done: false),
      CourseModule(n: 5, title: 'Design rules for school posts', meta: 'Video · 8 min', done: false),
      CourseModule(n: 6, title: 'Delivery standards and file naming', meta: 'PDF · 4 min read', done: false),
    ],
  );

  static const List<JoinRequest> requests = [
    JoinRequest(id: 'r1', person: 'hamza', team: 'design', when: '2 days ago', note: 'I shoot and edit on my phone, and I built the multimedia class site. I want to do the match day graphics.'),
    JoinRequest(id: 'r2', person: 'laila', team: 'photo', when: '5 days ago', note: 'I covered the book fair for the yearbook last term. I have my own camera and can shoot after school.'),
  ];

  static const List<ActivityItem> activity = [
    ActivityItem(who: 'salma', text: 'moved “Medal ceremony backdrop” to review', when: '12m'),
    ActivityItem(who: 'ali', text: 'uploaded 214 frames to Sports Day', when: '2h'),
    ActivityItem(who: 'jana', text: 'commented on Winter concert recap', when: '3h'),
    ActivityItem(who: 'nour', text: 'completed “Courtside set, second half”', when: '4h'),
  ];

  /// The sign-in list, in the prototype's order.
  static const List<List<String>> demoAccounts = [
    ['maha', 'Admin · every team'],
    ['omar', 'Lead · Graphic Design'],
    ['salma', 'Member · Graphic Design'],
    ['hamza', 'Guest · course only'],
  ];
}
