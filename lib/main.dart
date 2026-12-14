import 'package:material_ui/material_ui.dart';
import 'package:flutter05_spring_post/post_service.dart';

void main(){
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home : MainApp(),
  ));
}

class MainApp extends StatefulWidget{
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  // late는 non-nullable(null을 허용하지 않는) 변수의 초기화를 선언시점이 아닌 나중으로 미룸
  final PostService _postService = PostService();
  late Future<dynamic> _postsFuture;

  @override
  void initState() {
    super.initState();
    _loadPosts(); //화면 시작시 게시글 가져오기
  }
  //////////
  ///로딩 시
  void _loadPosts(){
    setState(() {
      _postsFuture = _postService.fecthPosts();
    });
  }
  //// 추가
  void _showAddDialog(){
    final titleController = TextEditingController();
    final contentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) =>AlertDialog(
        title: const Text('새 글 작성'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: '제목'),
            ),
            const SizedBox(height: 8,),
            TextField(
              controller : contentController,
              decoration: const InputDecoration(labelText: '내용'),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: ()=>Navigator.pop(context),
            child: const Text('취소')
          ),
          ElevatedButton(
            onPressed: () async{
              if(titleController.text.isEmpty || contentController.text.isEmpty) return;
              await _postService.createPost(titleController.text, contentController.text);
              Navigator.pop(context);
              _loadPosts();
            }, 
            child: const Text('등록'))

        ],
      )
    );

  }

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spring Post APP'),
        actions: [
          IconButton(
            onPressed: _loadPosts,
            icon: const Icon(Icons.refresh))
        ],
      ),
      body: FutureBuilder(
        future: _postsFuture,
        builder: (context,snapshot){
          //1. 로딩 중일때
          if(snapshot.connectionState == ConnectionState.waiting){
            return const Center(child: CircularProgressIndicator(),);
          }
          //2. 에러 발생
          if(snapshot.hasError){
            return Center(
              child: Text('데이터를 불러오지 못함 \n${snapshot.error}',
                           textAlign: TextAlign.center,
                           style: const TextStyle(color:Colors.red),
              ),
            );
          }
          //3. 데이터가 비어있을때 
         final posts = snapshot.data ?? [];
         if(posts.isEmpty){
          return const Center(child: Text('작성된 게시글이 없습니다.'),);
         }
         // 정상수행
         return ListView.separated(
            itemBuilder: (context, index){
              final post = posts[index];
              return ListTile(
                title : Text(
                  post['title'] ?? '제목없음',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  post['content'] ?? '내용 없음',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text('#${post['num']}'),
              );  
            }, 
            separatorBuilder: (context, inedex) => const Divider(height: 1,),
            itemCount: posts.length,
          );
        }
      ),
     floatingActionButton:  FloatingActionButton(
      onPressed: _showAddDialog,
      child: const Icon(Icons.add),),
    );
  }

}