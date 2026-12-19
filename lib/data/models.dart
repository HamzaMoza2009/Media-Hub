// The prototype's data shapes. Fields the prototype mutates (a task's owner,
// a task's status, a subtask's status) are mutable here too.

class Person {
  const Person({
    required this.id,
    required this.name,
    required this.role,
    required this.team,
    required this.title,
    required this.color,
    required this.initials,
  });

  final String id;
  final String name;
  final String role; // admin | lead | member | guest
  final String team; // design | photo | edit | all | none
  final String title;
  final String color;
  final String initials;

  String get firstName => name.split(' ').first;
}

class Team {
  const Team({required this.id, required this.name, required this.lead});

  final String id;
  final String name;
  final String lead;

  String get shortName {
    switch (id) {
      case 'design':
        return 'Design';
      case 'photo':
        return 'Photo';
      case 'edit':
        return 'Editing';
    }
    return name;
  }
}

class Subtask {
  Subtask({required this.id, required this.title, required this.assignee, required this.status});

  final String id;
  final String title;
  String assignee;
  String status; // todo | progress | review | done
}

class Attachment {
  const Attachment({required this.name, required this.type, this.src, this.size = ''});

  final String name;
  final String type; // file | img
  final String? src;
  final String size;

  String get ext {
    final dot = name.lastIndexOf('.');
    return dot == -1 ? type.toUpperCase() : name.substring(dot + 1).toUpperCase();
  }
}

class Comment {
  const Comment({required this.who, required this.when, required this.text});

  final String who;
  final String when;
  final String text;
}

class Task {
  Task({
    required this.id,
    required this.type,
    required this.team,
    required this.title,
    required this.desc,
    required this.assignee,
    required this.status,
    required this.priority,
    required this.deadline,
    required this.due,
    required this.image,
    required this.subtasks,
    required this.attachments,
    required this.comments,
    this.teams = const [],
    this.leaderId = '',
    this.memberId = '',
    this.leaderStatus = 'none',
    this.finalStatus = 'none',
    this.versions = 1,
    this.submitted = '',
    this.leaderNote = '',
    this.memberNote = '',
    this.finalNote = '',
    this.parentId = '',
    this.treePos = 0,
  });

  final String id;
  final String type; // normal | tree
  final String team;
  final String title;
  final String desc;
  String? assignee;
  String status;
  final String priority;
  final String deadline;
  final String due;
  final String? image;
  final List<Subtask> subtasks;
  final List<Attachment> attachments;
  final List<Comment> comments;

  /// Departments the task touches. Falls back to the owning team when the
  /// task has no subtasks in other departments.
  final List<String> teams;

  // The review pipeline. `leaderStatus` is the team leader gate
  // (none | pending | approved | revision); `finalStatus` is Miss Maha's
  // final approval (none | awaiting | approved | revision).
  final String leaderId;
  final String memberId;
  String leaderStatus;
  String finalStatus;
  int versions;
  String submitted;
  String leaderNote;
  String memberNote;
  String finalNote;

  /// Set on a real subtask task: the tree it belongs to, and its position in
  /// that tree. Empty for a normal task and for the tree itself.
  final String parentId;
  final int treePos;

  bool get isTree => type == 'tree';
  bool get isSubtask => parentId.isNotEmpty;
  bool get late => deadline.startsWith('Overdue');
  String get shortTitle => title.split('—').first.trim();
}

class AssetItem {
  const AssetItem({
    required this.id,
    required this.name,
    required this.cat,
    required this.type,
    required this.kind,
    required this.size,
    required this.img,
    required this.updated,
  });

  final String id;
  final String name;
  final String cat;
  final String type; // img | vid | fil
  final String kind;
  final String size;
  final String img;
  final String updated;
}

class DriveFile {
  const DriveFile({
    required this.id,
    required this.name,
    required this.kind,
    required this.size,
    required this.by,
    required this.when,
    required this.folder,
    required this.img,
  });

  final String id;
  final String name;
  final String kind;
  final String size;
  final String by;
  final String when;
  final String folder;
  final String img;
}

class CourseModule {
  const CourseModule({required this.n, required this.title, required this.meta, required this.done});

  final int n;
  final String title;
  final String meta;
  final bool done;
}

class Course {
  const Course({required this.title, required this.blurb, required this.modules});

  final String title;
  final String blurb;
  final List<CourseModule> modules;
}

class JoinRequest {
  const JoinRequest({required this.id, required this.person, required this.team, required this.when, required this.note});

  final String id;
  final String person;
  final String team;
  final String when;
  final String note;
}

class ActivityItem {
  const ActivityItem({required this.who, required this.text, required this.when});

  final String who;
  final String text;
  final String when;
}

class Progress {
  const Progress({required this.done, required this.total});

  final int done;
  final int total;
  int get pct => total == 0 ? 0 : ((done / total) * 100).round();
}

class ChatMessage {
  const ChatMessage({required this.role, required this.html});

  final String role; // user | ai
  final String html;
}
