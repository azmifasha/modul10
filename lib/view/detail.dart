import 'package:flutter/material.dart';
import 'package:game_app/viewmodel/fetchgame.dart';
import 'package:game_app/model/detailgame.dart';
import 'package:readmore/readmore.dart';

class Detail extends StatelessWidget {
  final int gameTerpilih;
  const Detail({super.key, required this.gameTerpilih});

  //  Ambil data detail game dari API
  Future<DetailGame> fetchData() async {
    final jsonData = await fetchDataFromAPI(gameTerpilih);
    return DetailGame.fromJson(jsonData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.amberAccent.shade400,
      body: FutureBuilder(
        future: fetchData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('Data tidak tersedia'));
          } else {
            final game = snapshot.data!;
            return Column(
              children: [
                // Header gambar + tombol back
                SizedBox(
                  width: double.infinity,
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(25),
                          bottomRight: Radius.circular(25),
                        ),
                        child: Image.network(
                          game.thumbnail,
                          fit: BoxFit.cover,
                          height: 300,
                        ),
                      ),
                      Positioned(
                        top: 25,
                        left: 10,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(0.8),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_outlined,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Bagian informasi system requirement + screenshot + deskripsi
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            // Judul system requirement
                            SizedBox(
                              width: double.maxFinite,
                              child: Text(
                                'Minimum System Requirements',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54.withOpacity(0.8),
                                ),
                              ),
                            ),

                            //  Isi requirement (aman jika null)
                            Column(
                              children: [
                                (() {
                                  final minReq = game.minimum_system_requirements;
                                  return _requirementRow('OS', minReq?.os ?? '-');
                                })(),
                                (() {
                                  final minReq = game.minimum_system_requirements;
                                  return _requirementRow('Processor', minReq?.processor ?? '-');
                                })(),
                                (() {
                                  final minReq = game.minimum_system_requirements;
                                  return _requirementRow('Memory', minReq?.memory ?? '-');
                                })(),
                                (() {
                                  final minReq = game.minimum_system_requirements;
                                  return _requirementRow('Graphics', minReq?.graphics ?? '-');
                                })(),
                                (() {
                                  final minReq = game.minimum_system_requirements;
                                  return _requirementRow('Storage', minReq?.storage ?? '-');
                                })(),
                              ],
                            ),

                            //  Screenshot horizontal
                            Container(
                              height: 200,
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: (() {
                                  final widgets = <Widget>[];
                                  final count = (game.screenshots?.length ?? 0) < 3
                                      ? (game.screenshots?.length ?? 0)
                                      : 3;
                                  for (var i = 0; i < count; i++) {
                                    final img = game.screenshots[i].image;
                                    widgets.add(_itemList(img));
                                    if (i < count - 1) {
                                      widgets.add(const SizedBox(width: 15));
                                    }
                                  }
                                  if (widgets.isEmpty) {
                                    widgets.add(Center(
                                      child: Text('No screenshots available', style: TextStyle(color: Colors.black54.withOpacity(0.8))),
                                    ));
                                  }
                                  return widgets;
                                })(),
                              ),
                            ),

                            //  Deskripsi game
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 5),
                              child: ReadMoreText(
                                game.description,
                                trimLines: 2,
                                colorClickableText:
                                    Colors.amberAccent.shade400,
                                trimMode: TrimMode.Line,
                                style: TextStyle(
                                  color: Colors.black54.withOpacity(0.8),
                                  height: 1.5,
                                ),
                                trimCollapsedText: 'more',
                                trimExpandedText: 'less',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}

//  Method untuk menampilkan gambar screenshot horizontal
SizedBox _itemList(String url) {
  return SizedBox(
    width: 250,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Image.network(
        url,
        fit: BoxFit.cover,
      ),
    ),
  );
}

// Method untuk menampilkan setiap baris system requirement
Row _requirementRow(String title, String value) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        flex: 3,
        child: Text(
          title,
          style: TextStyle(color: Colors.black54.withOpacity(0.8)),
        ),
      ),
      Expanded(
        flex: 1,
        child: Text(
          ':',
          style: TextStyle(color: Colors.black54.withOpacity(0.8)),
        ),
      ),
      Expanded(
        flex: 8,
        child: Text(
          value,
          style: TextStyle(color: Colors.black54.withOpacity(0.8)),
        ),
      ),
    ],
  );
}
