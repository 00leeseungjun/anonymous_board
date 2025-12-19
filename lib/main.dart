import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 추가

void main() async {
  // 1. 플러터 프레임워크가 준비될 때까지 기다림
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // 2. 파이어베이스 연결 시도 (반드시 await가 있어야 함)
    await Firebase.initializeApp();
    debugPrint("✅ 파이어베이스 연결 성공!");
  } catch (e) {
    debugPrint("❌ 파이어베이스 초기화 에러: $e");
  }

  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: BoardPage(),
  ));
}

// [데이터 모델] 서버와 통신하기 위해 ID 필드를 추가했습니다.
class Post {
  final String id;
  final String title;
  final String content;

  Post({required this.id, required this.title, required this.content});
}

// [1] 게시판 메인 화면 (실시간 서버 연동)
class BoardPage extends StatelessWidget {
  const BoardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('익명 게시판'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      // StreamBuilder를 사용하면 서버에 데이터가 추가될 때 앱이 자동으로 새로고침됩니다.
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('posts')
            .orderBy('createdAt', descending: true) // 최신글이 위로 오게 정렬
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("에러 발생"));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(data['title'] ?? '제목 없음'),
                  subtitle: Text(data['content'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(
                          id: docs[index].id,
                          title: data['title'],
                          content: data['content'],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const WritePage()),
        ),
        child: const Icon(Icons.edit, color: Colors.white),
      ),
    );
  }
}

// [2] 글 상세보기 화면
class DetailPage extends StatelessWidget {
  final String id;
  final String title;
  final String content;

  const DetailPage({super.key, required this.id, required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('상세 보기')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Divider(height: 30),
            Text(content, style: const TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}

// [3] 글 쓰기 화면 (서버 저장 로직 추가)
class WritePage extends StatefulWidget {
  const WritePage({super.key});

  @override
  State<WritePage> createState() => _WritePageState();
}

class _WritePageState extends State<WritePage> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  bool isSaving = false; // 저장 중 로딩 표시용

  // 서버에 저장하는 함수
  Future<void> savePost() async {
    if (titleController.text.isEmpty || contentController.text.isEmpty) return;

    setState(() => isSaving = true);

    try {
      await FirebaseFirestore.instance.collection('posts').add({
        'title': titleController.text,
        'content': contentController.text,
        'createdAt': FieldValue.serverTimestamp(), // 서버 시간 저장
      });
      if (mounted) Navigator.pop(context); // 저장 후 돌아가기
    } catch (e) {
      debugPrint("저장 실패: $e");
      setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('글 쓰기')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: '제목', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            Expanded(
              child: TextField(
                controller: contentController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(labelText: '내용', border: OutlineInputBorder()),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
                onPressed: isSaving ? null : savePost, // 저장 중에는 버튼 비활성화
                child: isSaving 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text('작성 완료'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}