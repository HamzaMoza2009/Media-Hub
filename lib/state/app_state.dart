import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models.dart';
import '../data/seed.dart';
import 'assistant.dart';

/// What a role can reach, from the prototype's `CAPS` table.
class Caps {
  const Caps({
    required this.tasks,
    required this.createTask,
    required this.library,
    required this.manageLibrary,
    required this.teamScope,
    required this.admin,
    required this.course,
  });

  final bool tasks;
  final bool createTask;
  final bool library;
  final bool manageLibrary;
  final String teamScope; // none | own | all
  final bool admin;
  final bool course;
}

const Map<String, Caps> caps = {
  'guest': Caps(
    tasks: false,
    createTask: false,
    library: false,
    manageLibrary: false,
    teamScope: 'none',
    admin: false,
    course: true,
  ),
  'member': Caps(
    tasks: true,
    createTask: false,
    library: true,
    manageLibrary: false,
    teamScope: 'own',
    admin: false,
    course: false,
  ),
  'lead': Caps(
    tasks: true,
    createTask: true,
    library: true,
    manageLibrary: false,
    teamScope: 'own',
    admin: false,
    course: false,
  ),
  'admin': Caps(
    tasks: true,
    createTask: true,
    library: true,
    manageLibrary: true,
    teamScope: 'all',
    admin: true,
    course: false,
  ),
};

class NavItem {
  const NavItem({required this.path, required this.label, required this.icon});

  final String path;
  final String label;
  final String icon;
}

class ComposeDraft {
  String title = '';
  String desc = '';
  String type = 'normal';
  String team = 'design';
  String due = '';
  String priority = 'medium';
  List<Attachment> files = <Attachment>[];

  /// Titles typed into the create sheet's Subtasks section. Only a tree task
  /// keeps them, and they arrive unowned and In progress, like the seed's subtasks.
  List<String> subtasks = <String>[];
}

class ShareDraft {
  ShareDraft({
    required this.kind,
    required this.id,
    required this.img,
    required this.isVideo,
    required this.title,
    required this.res,
    required this.dur,
    required this.caption,
  });

  final String kind;
  final String id;
  final String img;
  final bool isVideo;
  final String title;
  final String res;
  final String dur;
  String caption;
  String? sent;
}

class NotificationItem {
  const NotificationItem({
    required this.icon,
    required this.title,
    required this.meta,
    required this.unread,
  });

  final String icon;
  final String title;
  final String meta;
  final bool unread;
}

class AppState extends ChangeNotifier {
  Person? user;
  String route = '/signin';
  String filter = 'all';
  String team = 'all';
  String cat = 'All';
  String query = '';
  String libTab = 'drive';
  List<ChatMessage> chat = [];
  List<JoinRequest> requests = List.of(Seed.requests);
  final Map<int, bool> course = {};
  String applyTeam = 'design';
  bool applied = false;
  bool loading = false;
  String theme = 'dark';
  bool notifOpen = false;
  bool notifRead = false;
  String? taskSheet;
  ComposeDraft? compose;
  ShareDraft? share;
  String? toastMessage;
  int toastSeq = 0;

  final List<Task> tasks = Seed.tasks();

  /// The live roster. Starts from the seed and changes when a join request is
  /// approved with a department and a role.
  final List<Person> roster = List<Person>.of(Seed.people);

  Timer? _loadTimer;
  Timer? _toastTimer;

  bool get isDark => theme == 'dark';

  Person person(String? id) {
    if (id == null || id.isEmpty) {
      return const Person(
        id: '',
        name: 'Unassigned',
        role: '',
        team: '',
        title: 'Unassigned',
        color: '#8a8a95',
        initials: '—',
      );
    }
    for (final p in roster) {
      if (p.id == id) return p;
    }
    return Person(
      id: id,
      name: id,
      role: '',
      team: 'design',
      title: '',
      color: '#8a8a95',
      initials: '?',
    );
  }

  /// A task's team leader. Most seed tasks don't carry an explicit leaderId,
  /// so fall back to the team's own lead: the review trail must name a real
  /// person, never "Unassigned".
  Person leaderOf(Task t) {
    if (t.leaderId.isNotEmpty) return person(t.leaderId);
    return person(Seed.teams[t.team]?.lead);
  }

  Person? get currentUser => user;

  Caps get capsFor => caps[user?.role ?? 'guest']!;

  String teamName(Person? u) {
    if (u == null || u.team.isEmpty) return 'No team';
    final t = Seed.teams[u.team];
    return t?.name ?? 'No team';
  }

  Task? task(String id) {
    for (final t in tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// A tree's progress comes from its real subtask tasks, and the tree's own
  /// status follows them: it is never set by hand.
  Progress? progressOf(Task t) {
    if (!t.isTree) return null;
    final kids = subtasksOf(t.id);
    if (kids.isNotEmpty) {
      final done = kids.where((k) => k.status == 'done').length;
      return Progress(done: done, total: kids.length);
    }
    if (t.subtasks.isEmpty) return const Progress(done: 0, total: 0);
    final done = t.subtasks.where((s) => s.status == 'done').length;
    return Progress(done: done, total: t.subtasks.length);
  }

  /// Mirror a subtask task back onto its tree: the tree keeps the status list
  /// the detail screen draws, and the tree's own status and progress are
  /// derived from the subtasks rather than edited.
  void _syncTree(Task child) {
    if (!child.isSubtask) return;
    final p = task(child.parentId);
    if (p == null) return;
    if (child.treePos >= 1 && child.treePos <= p.subtasks.length) {
      p.subtasks[child.treePos - 1].status = child.status;
      p.subtasks[child.treePos - 1].assignee = child.assignee ?? '';
    }
    final kids = subtasksOf(p.id);
    if (kids.isEmpty) return;
    if (kids.every((k) => k.status == 'done')) {
      // Every subtask through is not the tree being finished: the tree still
      // waits on Miss Maha's final approval, and only that makes it done.
      p.status = p.finalStatus == 'approved' ? 'done' : 'review';
    } else if (kids.any((k) => k.status == 'review')) {
      p.status = 'review';
    } else {
      p.status = 'progress';
    }
  }

  /// The real tasks that make up a tree, in order.
  List<Task> subtasksOf(String parentId) =>
      tasks.where((t) => t.parentId == parentId).toList()
        ..sort((a, b) => a.treePos.compareTo(b.treePos));

  List<Task> taskScope() {
    final u = user;
    if (u == null) return const [];
    final c = capsFor;
    if (!c.tasks) return const [];
    if (u.role == 'admin') {
      return team == 'all'
          ? tasks
          : tasks.where((t) => t.team == team).toList();
    }
    final teamTasks = tasks.where((t) => t.team == u.team);
    if (u.role == 'lead') return teamTasks.toList();
    // A member works their own tasks and picks from the open pool. Another
    // member's task is theirs, so it stays out of this member's list, counts
    // and home screen. Work they delivered and that now sits in review is
    // still theirs, because it is still assigned to them.
    return teamTasks
        .where((t) => t.assignee == u.id || (t.assignee == null && t.status != 'done'))
        .toList();
  }

  int get courseDone {
    final mods = Seed.course.modules;
    return mods.where((m) => m.done || (course[m.n] ?? false)).length;
  }

  bool get courseComplete => courseDone >= Seed.course.modules.length;

  List<NavItem> navFor(Person? u) {
    if (u == null) return const [];
    if (u.role == 'guest') {
      return const [
        NavItem(path: '/course', label: 'Course', icon: 'play'),
        NavItem(path: '/status', label: 'Status', icon: 'file'),
      ];
    }
    final base = <NavItem>[
      const NavItem(path: '/home', label: 'Home', icon: 'home'),
      const NavItem(path: '/tasks', label: 'Tasks', icon: 'tasks'),
    ];
    if (u.role == 'admin') {
      base.add(
        const NavItem(path: '/requests', label: 'Approvals', icon: 'userPlus'),
      );
    }
    base.add(
      const NavItem(path: '/library', label: 'Library', icon: 'library'),
    );
    if (u.role == 'lead') {
      base.add(const NavItem(path: '/team', label: 'Team', icon: 'users'));
    }
    return base.length > 5 ? base.sublist(0, 5) : base;
  }

  static const Map<String, List<String>> _routes = {
    'guest': [
      '/home',
      '/course',
      '/status',
      '/apply',
      '/assistant',
      '/profile',
    ],
    'member': [
      '/home',
      '/tasks',
      '/library',
      '/assistant',
      '/profile',
    ],
    'lead': [
      '/home',
      '/tasks',
      '/new-task',
      '/library',
      '/team',
      '/assistant',
      '/profile',
    ],
    'admin': [
      '/home',
      '/tasks',
      '/new-task',
      '/library',
      '/team',
      '/assistant',
      '/admin',
      '/requests',
      '/profile',
    ],
  };

  bool canVisit(String path) {
    final u = user;
    if (u == null) return path == '/signin';
    if (path == '/signin') return true;
    final list = _routes[u.role] ?? const <String>[];
    final base = path.startsWith('/tasks/') ? '/tasks' : path;
    return list.contains(base);
  }

  String pageTitle(String path) {
    if (path.startsWith('/tasks/')) return 'Task detail';
    const titles = {
      '/home': 'Home',
      '/tasks': 'Tasks',
      '/new-task': 'New task',
      '/library': 'Library',
      '/team': 'Team',
      '/assistant': 'Assistant',
      '/admin': 'Overview',
      '/requests': 'Approvals',
      '/course': 'Course',
      '/status': 'Application',
      '/apply': 'Application',
      '/profile': 'Profile',
    };
    return titles[path] ?? 'Media Hub';
  }

  void closeOverlays() {
    compose = null;
    share = null;
    notifOpen = false;
    taskSheet = null;
  }

  void go(String path) {
    var target = path;
    if (!canVisit(target)) {
      target = (user != null && user!.role == 'guest') ? '/course' : '/home';
    }
    // A guest applies only once every module is done.
    if (target == '/apply' && user?.role == 'guest' && !courseComplete) {
      target = '/course';
    }
    route = target;
    closeOverlays();
    loading = true;
    notifyListeners();
    _loadTimer?.cancel();
    _loadTimer = Timer(const Duration(milliseconds: 330), () {
      loading = false;
      notifyListeners();
    });
  }

  void signIn(String id) {
    user = person(id);
    chat = [];
    applied = false;
    course.clear();
    go(user!.role == 'guest' ? '/course' : '/home');
  }

  void signOut() {
    user = null;
    chat = [];
    share = null;
    go('/signin');
  }

  void setTheme(String value) {
    final next = value == 'toggle' ? (isDark ? 'light' : 'dark') : value;
    if (next == theme) return;
    theme = next;
    notifyListeners();
  }

  void openNotifications() {
    share = null;
    notifOpen = true;
    notifyListeners();
  }

  void closeNotifications() {
    notifOpen = false;
    notifyListeners();
  }

  void markNotificationsRead() {
    notifRead = true;
    notifyListeners();
    toast('All caught up');
  }

  void openTaskSheet(String id) {
    taskSheet = id;
    notifyListeners();
  }

  void closeTaskSheet() {
    taskSheet = null;
    go('/tasks');
  }

  List<NotificationItem> notifications() {
    if (notifRead) return const [];
    return const [
      NotificationItem(
        icon: 'tasks',
        title: 'Omar assigned you “Basketball semifinal gallery”',
        meta: '12 min ago',
        unread: true,
      ),
      NotificationItem(
        icon: 'message',
        title: 'Salma commented on “Team portrait retouch — batch 2”',
        meta: '1 hour ago',
        unread: true,
      ),
      NotificationItem(
        icon: 'clock',
        title: '“Instagram carousel — semifinal result” is due today',
        meta: '3 hours ago',
        unread: false,
      ),
      NotificationItem(
        icon: 'userPlus',
        title: 'Laila Ibrahim applied to join Photography',
        meta: 'yesterday',
        unread: false,
      ),
    ];
  }

  // ---------------- tasks ----------------
  void claimTask(String id) {
    final t = task(id);
    final u = user;
    if (t == null || u == null || t.assignee != null) return;
    if (t.isTree) {
      toast('A tree task is not claimed — pick up one of its subtasks');
      return;
    }
    if (!canClaimWork) return;
    t.assignee = u.id;
    t.status = 'progress';
    _syncTree(t);
    toast('Claimed — ${t.shortTitle} is yours');
    notifyListeners();
  }

  void releaseTask(String id, {bool navigate = true}) {
    final t = task(id);
    final u = user;
    if (t == null || u == null) return;
    if (t.assignee != u.id && u.role != 'admin' && !isLead) return;
    // Unassigning work that sits in the review pipeline clears the gate, so it
    // does not stay in the leader's or Miss Maha's queue with nobody on it.
    if (t.leaderStatus != 'none' || t.finalStatus != 'none') {
      t.leaderStatus = 'none';
      t.finalStatus = 'none';
      t.status = 'progress';
    }
    t.assignee = null;
    _syncTree(t);
    toast('Released to the open pool');
    if (navigate) go('/tasks');
  }

  void toggleComplete(String id) {
    final t = task(id);
    if (t == null) return;
    t.status = t.status == 'done' ? 'progress' : 'done';
    toast(
      t.status == 'done' ? 'Task marked done — share it now' : 'Task reopened',
    );
    notifyListeners();
  }

  void toggleSubtask(String taskId, String subtaskId) {
    final t = task(taskId);
    if (t == null) return;
    for (final s in t.subtasks) {
      if (s.id != subtaskId) continue;
      s.status = s.status == 'done' ? 'progress' : 'done';
      final pr = progressOf(t)!;
      if (pr.done == pr.total && t.status != 'review' && t.status != 'done') {
        // A tree task whose last subtask lands still has to pass the leader gate.
        if (t.leaderStatus == 'revision' || t.finalStatus == 'revision') {
          t.versions++;
        }
        t.status = 'review';
        t.leaderStatus = 'pending';
        t.finalStatus = 'none';
        t.submitted = nowLabel();
      }
      toast(
        'Subtask ${s.status == 'done' ? 'done' : 'reopened'} · parent ${pr.done}/${pr.total}',
      );
      break;
    }
    notifyListeners();
  }

  /// Moving work back and forward is the team leader's gate, not a blind
  /// status cycle: nobody else can move a task between lanes.
  bool get isLead => user?.role == 'lead';

  /// Picking work up out of the pool belongs to the people who do the work.
  /// Miss Maha administers and does not take tasks; a guest only watches.
  bool get canClaimWork {
    final role = user?.role;
    return role != 'admin' && role != 'guest';
  }

  /// Forward is the leader's approval. It takes the task through review and
  /// lands it in Miss Maha's final approval queue, the same path the leader
  /// strip uses.
  void moveForward(String id) {
    final t = task(id);
    if (t == null || !isLead) return;
    if (t.assignee == null) {
      toast('Nobody owns this task yet');
      return;
    }
    // Only work the member actually handed in goes up: a lead cannot forward a
    // task that is still being worked on.
    if (t.status != 'review') {
      toast('${t.shortTitle} has not been submitted yet');
      return;
    }
    // And never their own work: the lead's approval is a check, so the person
    // who did the work cannot be the one who clears it.
    if (t.assignee == user!.id) {
      toast('You cannot approve your own work');
      return;
    }
    if (t.status == 'done' ||
        t.finalStatus == 'awaiting' ||
        t.finalStatus == 'approved') {
      toast('${t.shortTitle} is already with Miss Maha');
      return;
    }
    if (t.isTree) {
      final kids = subtasksOf(t.id);
      // The same test the hand-off uses: a tree cannot go up while one of its
      // parts is still with Miss Maha.
      if (kids.any((k) => k.status != 'done')) {
        toast('${t.shortTitle} waits for its subtasks to be done');
        return;
      }
    }
    leaderDecide(id, true);
  }

  /// Back returns the task to the member, and the note is required: it opens
  /// the same revision sheet the leader strip uses.
  /// The member's one move: submit their own finished work for the lead's
  /// review. The button reads "Submit for review"; the old "Deliver files" is
  /// gone, by Hamza's call.
  void deliverFiles(String id) {
    final t = task(id);
    final u = user;
    if (t == null || u == null) return;
    if (t.isTree) return;
    if (t.assignee != u.id || t.status == 'review' || t.status == 'done') return;
    submitForReview(id);
  }

  void moveBack(String id) {
    final t = task(id);
    if (t == null || !isLead) return;
    if (t.status == 'done') {
      toast('Done work cannot go back');
      return;
    }
    if (t.assignee == null) {
      toast('Nobody owns this task yet');
      return;
    }
    // Back is the mirror of forward: only submitted work sits in review, so
    // only submitted work can be sent back. A task still in progress was never
    // handed in and cannot be bounced.
    if (t.status != 'review') {
      toast('${t.shortTitle} has not been submitted yet');
      return;
    }
    openRevisionNote(id);
  }


  // ---------------- revision note --------------
  /// Set while the leader is writing feedback for a revision. The note sheet
  /// lives in the overlay host so it never leaves the app's own styling.
  String? revisionTaskId;

  /// True when the note is Miss Maha's final-gate feedback rather than the team
  /// leader's. Same sheet, same statuses, different decision behind it.
  bool revisionFinal = false;

  void openRevisionNote(String id, {bool finalStage = false}) {
    revisionTaskId = id;
    revisionFinal = finalStage;
    notifyListeners();
  }

  void closeRevisionNote() {
    revisionTaskId = null;
    notifyListeners();
  }

  void sendRevisionNote(String note) {
    final id = revisionTaskId;
    if (id == null) return;
    if (note.trim().isEmpty) {
      toast('Add a note so the team knows what to change');
      return;
    }
    revisionTaskId = null;
    if (revisionFinal) {
      revisionFinal = false;
      finalDecide(id, false, note: note.trim());
    } else {
      leaderDecide(id, false, note: note.trim());
    }
  }

  void openCompose() {
    final u = user;
    final draft = ComposeDraft();
    draft.team = (u != null && Seed.teams.containsKey(u.team))
        ? u.team
        : 'design';
    compose = draft;
    notifyListeners();
    go('/new-task');
  }

  void closeCompose() {
    compose = null;
    go('/tasks');
  }

  static String fmtDue(String iso) {
    if (iso.isEmpty) return 'No deadline';
    final d = DateTime.tryParse('${iso}T12:00:00');
    if (d == null) return 'No deadline';
    const wd = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const mo = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${wd[d.weekday % 7]} ${d.day} ${mo[d.month - 1]}';
  }

  void createTask() {
    final c = compose;
    if (c == null || c.title.trim().isEmpty) return;
    final id = 't${tasks.length + 30}';
    final subs = <Subtask>[];
    if (c.type == 'tree') {
      for (final title in c.subtasks) {
        if (title.trim().isEmpty) continue;
        subs.add(
          Subtask(
            id: 's${subs.length + 1}',
            title: title.trim(),
            assignee: '',
            status: 'progress',
          ),
        );
      }
    }
    tasks.insert(
      0,
      Task(
        id: id,
        type: c.type,
        team: c.team,
        title: c.title.trim(),
        desc: c.desc.trim().isEmpty ? 'No description yet.' : c.desc.trim(),
        assignee: null,
        status: 'progress',
        priority: c.priority,
        deadline: fmtDue(c.due),
        due: c.due,
        image: 'assets/img/shoot-bookfair.jpg',
        subtasks: subs,
        comments: const [],
        attachments: List<Attachment>.of(c.files),
      ),
    );
    if (c.type == 'tree') {
      for (var i = 0; i < subs.length; i++) {
        tasks.add(
          Task(
            id: '$id-${subs[i].id}',
            type: 'normal',
            team: c.team,
            title: subs[i].title,
            desc: c.title.trim(),
            assignee: null,
            status: 'progress',
            priority: c.priority,
            deadline: fmtDue(c.due),
            due: c.due,
            image: null,
            subtasks: const [],
            comments: const [],
            attachments: const [],
            parentId: id,
            treePos: i + 1,
          ),
        );
      }
    }
    final wasTree = c.type == 'tree';
    compose = null;
    taskSheet = null;
    filter = 'all';
    toast(
      wasTree
          ? 'Tree task created — it is in the open pool'
          : 'Task created — it is in the open pool',
    );
    go('/tasks');
  }

  // ---------------- review pipeline --------------
  /// Every department a task touches: its own team plus the teams of the
  /// people who own its subtasks.
  List<String> deptsOf(Task t) {
    final out = <String>[t.team];
    for (final s in t.subtasks) {
      final team = person(s.assignee).team;
      if (Seed.teams.containsKey(team) && !out.contains(team)) out.add(team);
    }
    for (final d in t.teams) {
      if (Seed.teams.containsKey(d) && !out.contains(d)) out.add(d);
    }
    return out;
  }

  List<Task> get leaderQueue {
    final u = user;
    if (u == null) return const [];
    return tasks
        .where(
          (t) =>
              t.leaderStatus == 'pending' &&
              (u.role == 'admin' || t.team == u.team),
        )
        .toList();
  }

  List<Task> get finalQueue =>
      tasks.where((t) => t.finalStatus == 'awaiting').toList();

  List<Task> get revisionQueue =>
      tasks.where((t) => t.finalStatus == 'revision').toList();

  List<Task> get approvedQueue =>
      tasks.where((t) => t.finalStatus == 'approved').toList();

  static String nowLabel() {
    final d = DateTime.now();
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return 'Today $h:$m';
  }

  void submitForReview(String id) {
    final t = task(id);
    if (t == null) return;
    if (t.leaderStatus == 'revision' || t.finalStatus == 'revision') {
      t.versions++;
    }
    t.status = 'review';
    t.submitted = nowLabel();
    // A lead cannot approve their own work, and a team has one lead, so work
    // done by that lead has nobody to clear it in the lead stage: it goes
    // straight to Miss Maha instead of waiting for a person who cannot act.
    final ownWork = user != null && t.assignee == user!.id && user!.role == 'lead' && t.team == user!.team;
    if (ownWork) {
      t.leaderStatus = 'approved';
      t.leaderNote = 'Sent straight to Miss Maha: the person who did the work leads the team.';
      t.finalStatus = 'awaiting';
    } else {
      t.leaderStatus = 'pending';
    }
    _syncTree(t);
    toast(
      ownWork
          ? 'Sent to Miss Maha for final approval'
          : 'Sent to ${leaderOf(t).firstName == 'Unassigned' ? 'the team leader' : leaderOf(t).firstName} for review',
    );
    notifyListeners();
  }

  void leaderDecide(String id, bool approve, {String note = ''}) {
    final t = task(id);
    if (t == null) return;
    if (approve && t.assignee != null && t.assignee == user?.id) {
      toast('You cannot approve your own work');
      return;
    }
    if (approve) {
      t.leaderStatus = 'approved';
      t.leaderNote = note.trim().isEmpty
          ? 'Approved by the team leader.'
          : note.trim();
      // The lead's approval hands the work up, it does not finish it. Every
      // task waits on Miss Maha before it is Done, a subtask included.
      t.finalStatus = 'awaiting';
      t.status = 'review';
      if (t.isSubtask) _syncTree(t);
      toast('Approved — sent to Miss Maha for final approval');
    } else {
      t.leaderStatus = 'revision';
      t.finalStatus = 'none';
      t.status = 'progress';
      t.leaderNote = note.trim().isEmpty
          ? 'Sent back for revision.'
          : note.trim();
      _syncTree(t);
      if (t.isSubtask) {
        // Reopening a subtask takes the tree out of Miss Maha's revision
        // queue: the tree waits on this subtask again.
        final p = task(t.parentId);
        if (p != null && p.finalStatus == 'revision') {
          p.finalStatus = 'none';
          p.leaderStatus = 'pending';
          p.status = 'progress';
        }
      }
      toast('Sent back to the member for revision');
    }
    notifyListeners();
  }

  /// The tree follows its subtasks: once every one of them has passed its
  /// team lead, the whole tree goes to Miss Maha, exactly once.
  void _maybeSendTree(String parentId) {
    final p = task(parentId);
    if (p == null) return;
    if (p.finalStatus == 'awaiting' || p.finalStatus == 'approved') return;
    final kids = subtasksOf(parentId);
    if (kids.isEmpty) return;
    // The tree goes up once its parts are finished, not while they are still
    // waiting on Miss Maha, so a tree can never read Done ahead of a subtask.
    if (!kids.every((k) => k.status == 'done')) return;
    p.leaderStatus = 'approved';
    p.finalStatus = 'awaiting';
    p.status = 'review';
    p.submitted = nowLabel();
    p.leaderNote = 'Every subtask passed its team lead.';
    toast('${p.shortTitle} — every subtask is through, sent to Miss Maha');
  }

  /// When Miss Maha sends a tree back, it returns to the team lead, and the
  /// lead reopens the one subtask that needs the work: the rest stay as they
  /// are, and the tree waits for that subtask again.
  void reopenSubtask(String parentId, String subtaskId) {
    final p = task(parentId);
    if (p == null || !isLead) return;
    final pos = p.subtasks.indexWhere((s) => s.id == subtaskId);
    if (pos < 0) return;
    Task? child;
    for (final k in subtasksOf(parentId)) {
      if (k.treePos == pos + 1) child = k;
    }
    if (child == null) return;
    child.leaderStatus = 'none';
    child.finalStatus = 'none';
    child.status = 'progress';
    child.versions++;
    p.finalStatus = 'none';
    p.leaderStatus = 'pending';
    p.status = 'progress';
    _syncTree(child);
    toast(
      '${child.shortTitle} reopened — back with ${person(child.assignee).firstName}',
    );
    notifyListeners();
  }

  void finalDecide(String id, bool approve, {String note = ''}) {
    final t = task(id);
    if (t == null) return;
    if (approve) {
      t.finalStatus = 'approved';
      t.status = 'done';
      if (note.trim().isNotEmpty) t.finalNote = note.trim();
      if (t.isSubtask) {
        _syncTree(t);
        _maybeSendTree(t.parentId);
      }
      toast('Approved');
    } else {
      // Back goes to the team leader, not the member and not the pool: the
      // leader either sends it on with this note or unassigns it.
      t.finalStatus = 'revision';
      t.leaderStatus = 'pending';
      t.status = 'review';
      t.finalNote = note.trim();
      toast('Revision requested — back with the team leader');
    }
    notifyListeners();
  }

  // ---------------- share ----------------
  static String draftCaption(String kind, Object item) {
    if (kind == 'task') {
      final t = item as Task;
      final team = Seed.teams[t.team]!.name;
      return '${t.title} — $team team, Media Hub.\nShot, cut and graded by the school media team this week. #MediaHub #SchoolMedia';
    }
    final a = item as AssetItem;
    return '${a.name} from our ${a.cat} library.\nEverything the Media Hub team shoots and edits lives here. #MediaHub #SchoolMedia';
  }

  void openShare(String kind, String id) {
    if (kind == 'task') {
      final t = task(id);
      if (t == null) return;
      final isVideo = t.type == 'tree';
      share = ShareDraft(
        kind: kind,
        id: id,
        img: t.image ?? 'assets/img/shoot-track.jpg',
        isVideo: isVideo,
        title: t.title,
        res: isVideo ? '1920 × 1080' : '2400 × 1600',
        dur: isVideo ? (Seed.durations[t.id] ?? '00:42') : '',
        caption: draftCaption(kind, t),
      );
    } else {
      AssetItem? found;
      for (final a in Seed.library) {
        if (a.id == id) found = a;
      }
      if (found == null) return;
      final isVideo = found.type == 'vid';
      share = ShareDraft(
        kind: kind,
        id: id,
        img: found.img,
        isVideo: isVideo,
        title: found.name,
        res: isVideo ? '1920 × 1080' : '2400 × 1600',
        dur: isVideo ? (Seed.durations[found.id] ?? '00:42') : '',
        caption: draftCaption(kind, found),
      );
    }
    notifyListeners();
  }

  void closeShare() {
    share = null;
    notifyListeners();
  }

  void shareTo(String platform) {
    final s = share;
    if (s == null) return;
    s.sent = platform;
    toast('Opening $platform…');
    notifyListeners();
  }

  // ---------------- guest ----------------
  void toggleModule(int n) {
    course[n] = !(course[n] ?? false);
    notifyListeners();
    toast(course[n]! ? 'Module complete' : 'Module reopened');
  }

  void setApplyTeam(String id) {
    applyTeam = id;
    notifyListeners();
  }

  void apply() {
    applied = true;
    go('/status');
    toast('Application sent to Miss Maha');
  }

  // ---------------- approvals ----------------
  void resolveRequest(String id, bool approve, {String? team, String? role}) {
    JoinRequest? r;
    for (final item in requests) {
      if (item.id == id) r = item;
    }
    requests = requests.where((x) => x.id != id).toList();
    notifyListeners();
    if (r == null) {
      toast('Done');
      return;
    }
    if (!approve) {
      toast('Request declined');
      return;
    }
    final t = team ?? r.team;
    final newRole = role == 'lead' ? 'lead' : 'member';
    for (var i = 0; i < roster.length; i++) {
      if (roster[i].id != r.person) continue;
      final old = roster[i];
      roster[i] = Person(
        id: old.id,
        name: old.name,
        role: newRole,
        team: t,
        title:
            '${Seed.teams[t]!.name} · ${newRole == 'lead' ? 'Team Leader' : 'Member'}',
        color: old.color,
        initials: old.initials,
      );
      break;
    }
    toast(
      '${person(r.person).firstName} added to ${Seed.teams[t]!.name}${newRole == 'lead' ? ' as Team Leader' : ''}',
    );
  }

  // ---------------- assistant ----------------
  void ask(String question) {
    final u = user;
    if (u == null) return;
    chat = [
      ...chat,
      ChatMessage(role: 'user', html: question),
      ChatMessage(role: 'ai', html: aiReply(question, u, this)),
    ];
    notifyListeners();
  }

  // ---------------- filters ----------------
  void setFilter(String value) {
    filter = value;
    notifyListeners();
  }

  void setTeam(String value) {
    team = value;
    notifyListeners();
  }

  void setCat(String value) {
    cat = value;
    notifyListeners();
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void clearSearch() {
    query = '';
    cat = 'All';
    notifyListeners();
  }

  void setLibTab(String value) {
    libTab = value;
    cat = 'All';
    query = '';
    notifyListeners();
  }

  // ---------------- card swipes ----------------
  // Same transitions as the buttons, so a swipe can never put a task in a
  // state a button could not. Nothing is final until the undo lapses.
  bool canSubmitSwipe(Task t) =>
      user != null && !t.isTree && t.assignee == user!.id && t.status == 'progress';

  bool canReleaseSwipe(Task t) =>
      user != null && !t.isTree && t.assignee == user!.id && t.status == 'progress';

  /// The leader's own gesture on their team's work: right moves it forward,
  /// left sends it back. Same transitions as the buttons in the task detail.
  bool isTeamLeadOf(Task t) => user?.role == 'lead' && t.team == user!.team;

  bool canMoveForwardSwipe(Task t) =>
      isTeamLeadOf(t) &&
      t.assignee != null &&
      t.assignee != user!.id &&
      t.status == 'review' &&
      t.finalStatus != 'awaiting' &&
      t.finalStatus != 'approved' &&
      !(t.isTree && subtasksOf(t.id).any((k) => k.status != 'done'));

  bool canMoveBackSwipe(Task t) =>
      isTeamLeadOf(t) && t.assignee != null && t.status == 'review';

  bool canDecideSwipe(Task t) =>
      (user?.role == 'lead' && t.leaderStatus == 'pending' && t.status == 'review') ||
      (user?.role == 'admin' && t.finalStatus == 'awaiting' && t.status == 'review');

  Map<String, Object?>? _undo;
  String? undoLabel;

  void _snapshot(Task t, String label) {
    _undo = {
      'id': t.id,
      'status': t.status,
      'assignee': t.assignee,
      'leaderStatus': t.leaderStatus,
      'finalStatus': t.finalStatus,
      'versions': t.versions,
      'submitted': t.submitted,
    };
    undoLabel = label;
  }

  void swipeSubmit(String id) {
    final t = task(id);
    if (t == null || !canSubmitSwipe(t)) return;
    _snapshot(t, 'Sent for review');
    submitForReview(id);
    notifyListeners();
  }

  void swipeRelease(String id) {
    final t = task(id);
    if (t == null || !canReleaseSwipe(t)) return;
    _snapshot(t, 'Released to the pool');
    releaseTask(id, navigate: false);
  }

  void swipeApprove(String id) {
    final t = task(id);
    if (t == null || !canDecideSwipe(t)) return;
    _snapshot(t, 'Approved');
    if (user?.role == 'admin') {
      finalDecide(id, true);
    } else {
      leaderDecide(id, true);
    }
  }

  void swipeMoveForward(String id) {
    final t = task(id);
    if (t == null || !canMoveForwardSwipe(t)) return;
    _snapshot(t, 'Moved forward');
    moveForward(id);
  }

  void swipeMoveBack(String id) {
    final t = task(id);
    if (t == null || !canMoveBackSwipe(t)) return;
    openRevisionNote(id);
  }

  void swipeRevision(String id) {
    final t = task(id);
    if (t == null || !canDecideSwipe(t)) return;
    openRevisionNote(id, finalStage: user?.role == 'admin');
  }

  void undoLast() {
    final snap = _undo;
    if (snap == null) return;
    final t = task(snap['id'] as String);
    _undo = null;
    undoLabel = null;
    if (t != null) {
      t.status = snap['status'] as String;
      t.assignee = snap['assignee'] as String?;
      t.leaderStatus = snap['leaderStatus'] as String;
      t.finalStatus = snap['finalStatus'] as String;
      t.versions = snap['versions'] as int;
      t.submitted = snap['submitted'] as String;
      _syncTree(t);
      toast('Undone');
    }
    notifyListeners();
  }

  void clearUndo() {
    if (_undo == null) return;
    _undo = null;
    undoLabel = null;
    notifyListeners();
  }

  void notify() => notifyListeners();

  void toast(String message) {
    toastMessage = message;
    toastSeq++;
    notifyListeners();
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      toastMessage = null;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _loadTimer?.cancel();
    _toastTimer?.cancel();
    super.dispose();
  }
}
