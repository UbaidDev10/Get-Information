import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:http/http.dart' as http;
import 'package:tab_tester/landingpage/Homescreen.dart';

class ThirdPage extends StatefulWidget {
  const ThirdPage({Key? key}) : super(key: key);

  @override
  _ThirdPageState createState() => _ThirdPageState();
}

class IPO {
  final String? name;
  final num? market_cap;
  final num? volume_24h;
  final String? content;

  const IPO({
    required this.name,
    required this.market_cap,
    required this.volume_24h,
    required this.content,
  });

  factory IPO.fromJson(Map<String, dynamic> json) {
    return IPO(
      name: json['name'] as String?,
      market_cap: json['market_cap'] as num?,
      volume_24h: json['volume_24h'] as num?,
      content: json['content'] as String?,
    );
  }
}

class _ThirdPageState extends State<ThirdPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<IPO> _postList = <IPO>[];
  List<IPO> _totallist = <IPO>[];
  List<IPO> _searchResult = [];
  bool loading = false;
  var ranpos;

  Future<List<IPO>> fetchIPO() async {
    _postList = [];
    final response = await http
        .get(Uri.parse("https://api.coingecko.com/api/v3/coins/categories"));

    if (response.statusCode == 200) {
      // If the call to the server was successful, parse the JSON
      List<dynamic> values = <dynamic>[];
      values = json.decode(response.body);
      //print('total records fetched: ' + values.length.toString());

      if (values.isNotEmpty) {
        //print('total records fetched: ' + values.length.toString());
        for (int i = 0; i < values.length; i++) {
          if (values[i] != null) {
            Map<String, dynamic> map = values[i];
            _postList.add(IPO.fromJson(map));
            // debugPrint('Id-------${map['name']}');
          }
        }
        // print(
        //     'total _postList records fetched: ' + _postList['content'].toString());
      }
      return _postList;
    } else {
      // If that call was not successful, throw an error.
      throw Exception('Failed to load post');
    }
  }

  @override
  void initState() {
    super.initState();
    fetchIPO().then((value) => setState(() {
          loading = !loading;
          _totallist.addAll(_postList);
        }));
    loading = !loading;
  }

  filterSearchResults(String query) async {
    _searchResult.clear();
    if (query.isEmpty) {
      setState(() {});
      return;
    }
    _totallist.forEach((item) {
      if (item.name!.toLowerCase().contains(query)) {
        _searchResult.add(item);
      }
    });
    setState(() {});
  }

  TextEditingController controller = TextEditingController();
  BannerAd BAd = new BannerAd(
      size: AdSize.banner,
      adUnitId: 'ca-app-pub-4623834038967474/6919422177',
      listener: BannerAdListener(onAdLoaded: (Ad ad) {
        print('ad loaded successfully');
      }, onAdFailedToLoad: (Ad ad, LoadAdError error) {
        print('Ad failed');
        ad.dispose();
      }, onAdOpened: (Ad ad) {
        print('Ad opened');
      }),
      request: AdRequest());
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      endDrawer: ClickDrawer(),
      backgroundColor: Colors.grey[200],
      key: _scaffoldKey,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: AppBar(
          actions: [
            Container(
              margin: const EdgeInsets.fromLTRB(0, 10, 20, 0),
              child: AppBarButton(
                icon: Icons.more_horiz,
                onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
              ),
            ),
          ],
          //bottomOpacity: 0.0,
          iconTheme: const IconThemeData(color: Colors.black),
          backgroundColor: Colors.grey[200],
          elevation: 0,
          title: Container(
            margin: const EdgeInsets.fromLTRB(10, 30, 0, 10),
            child: const Text(
              'Coin Categories',
              style: TextStyle(color: Colors.black, fontSize: 28),
            ),
          ),
        ),
      ),
      body: GestureDetector(
        onTap: () {
          FocusScopeNode currentFocus = FocusScope.of(context);
          if (!currentFocus.hasPrimaryFocus) {
            currentFocus.unfocus();
          }
        },
        child: SingleChildScrollView(
          child: Center(
              child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(25, 0, 25, 0),
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.9,
                  height: MediaQuery.of(context).size.height * 0.1,
                  child: TextField(
                    onChanged: filterSearchResults,
                    controller: controller,
                    decoration: InputDecoration(
                      //labelText: "Search through name",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.0)),
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Search through name',
                    ),
                  ),
                ),
              ),
              loading
                  ? Loading()
                  : SizedBox(
                      width: MediaQuery.of(context).size.width * 1,
                      height: MediaQuery.of(context).size.height * 0.6,
                      child:
                          _searchResult.isNotEmpty || controller.text.isNotEmpty
                              ? ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: _searchResult.length,
                                  itemBuilder: (context, index) {
                                    return SizedBox(
                                      width: MediaQuery.of(context).size.width *
                                          0.9,
                                      child: SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.8,
                                        //height: MediaQuery.of(context).size.height * 0.9,
                                        child: GestureDetector(
                                          onTap: () {
                                            FocusScopeNode currentFocus =
                                            FocusScope.of(context);
                                            if (!currentFocus
                                                .hasPrimaryFocus) {
                                              currentFocus.unfocus();
                                            }
                                            showDialog(
                                                context: context,
                                                builder: (ctx) => Dialog(
                                                    backgroundColor:
                                                        Colors.transparent,
                                                    insetPadding:
                                                        const EdgeInsets
                                                                .fromLTRB(
                                                            0, 268, 0, 0),
                                                    child:
                                                        SingleChildScrollView(
                                                      child: Stack(
                                                        //overflow: Overflow.visible,
                                                        alignment: Alignment
                                                            .bottomCenter,
                                                        children: <Widget>[
                                                          Container(
                                                            width: MediaQuery.of(
                                                                        context)
                                                                    .size
                                                                    .width *
                                                                1,
                                                            height: MediaQuery.of(
                                                                        context)
                                                                    .size
                                                                    .height *
                                                                0.8,
                                                            decoration: const BoxDecoration(
                                                                borderRadius: BorderRadius.only(
                                                                    topLeft: Radius
                                                                        .circular(
                                                                            20),
                                                                    topRight: Radius
                                                                        .circular(
                                                                            20)),
                                                                color: Colors
                                                                    .white),
                                                            padding:
                                                                const EdgeInsets
                                                                        .fromLTRB(
                                                                    20,
                                                                    30,
                                                                    20,
                                                                    20),
                                                            child: Column(
                                                              mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .start,
                                                              crossAxisAlignment: CrossAxisAlignment.center,
                                                              children: [
                                                                Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  children: [
                                                                    const Text(
                                                                        "Name:  ",
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                20,
                                                                            fontWeight: FontWeight
                                                                                .bold),
                                                                        textAlign:
                                                                            TextAlign.center),
                                                                    SizedBox(
                                                                      child: Text(
                                                                          _searchResult[index]
                                                                              .name
                                                                              .toString(),
                                                                          style: const TextStyle(
                                                                              fontSize:
                                                                                  17),
                                                                          textAlign:
                                                                              TextAlign.center),
                                                                    ),
                                                                  ],
                                                                ),
                                                                const SizedBox(
                                                                    height: 5),
                                                                Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  children: [
                                                                    const Text(
                                                                        "Market Cap:  ",
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                20,
                                                                            fontWeight: FontWeight
                                                                                .bold),
                                                                        textAlign:
                                                                            TextAlign.center),
                                                                    Text(
                                                                        "\$" +
                                                                            _searchResult[index]
                                                                                .market_cap
                                                                                .toString(),
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                17),
                                                                        textAlign:
                                                                            TextAlign.center),
                                                                  ],
                                                                ),
                                                                const SizedBox(
                                                                    height: 5),
                                                                Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  children: [
                                                                    const Text(
                                                                        "Volume 24h:  ",
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                20,
                                                                            fontWeight: FontWeight
                                                                                .bold),
                                                                        textAlign:
                                                                            TextAlign.center),
                                                                    Text(
                                                                        _searchResult[index]
                                                                            .volume_24h
                                                                            .toString(),
                                                                        style: const TextStyle(
                                                                            fontSize:
                                                                                17),
                                                                        textAlign:
                                                                            TextAlign.center),
                                                                  ],
                                                                ),
                                                                const SizedBox(
                                                                    height: 5),
                                                                Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  children: const [
                                                                    Text(
                                                                        "Description:  ",
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                20,
                                                                            fontWeight: FontWeight
                                                                                .bold),
                                                                        textAlign:
                                                                            TextAlign.center),
                                                                  ],
                                                                ),
                                                                const SizedBox(
                                                                    height: 5),
                                                                Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                              .fromLTRB(
                                                                          5,
                                                                          0,
                                                                          5,
                                                                          0),
                                                                  child: Row(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .center,
                                                                    children: [
                                                                      Flexible(
                                                                        child:
                                                                            Align(
                                                                          child: Text(
                                                                              _searchResult[index].content.toString(),
                                                                              style: const TextStyle(
                                                                                fontSize: 16,
                                                                              ),
                                                                              textAlign: TextAlign.justify),
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    )));
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.fromLTRB(
                                                15, 0, 15, 0),
                                            child: Card(
                                              elevation: 2,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(20.0),
                                              ),
                                              color: Colors.white,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                        20, 10, 0, 0),
                                                child: Column(
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        const Text(
                                                          'Name:',
                                                          style: TextStyle(
                                                            fontSize: 20,
                                                            color: Colors.black,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 15),
                                                        SizedBox(
                                                          width: MediaQuery.of(
                                                                      context)
                                                                  .size
                                                                  .width *
                                                              0.6,
                                                          child: Text(
                                                            _searchResult[index]
                                                                .name
                                                                .toString(),
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 20,
                                                              color:
                                                                  Colors.black,
                                                            ),
                                                            textAlign: TextAlign
                                                                .center,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const Divider(height: 15),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        const Text(
                                                          'Market Cap:',
                                                          style: TextStyle(
                                                            fontSize: 20,
                                                            color: Colors.black,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 15),
                                                        Flexible(
                                                          child: Text(
                                                            "\$" +
                                                                _searchResult[index]
                                                                    .market_cap
                                                                    .toString(),
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 20,
                                                              color: Colors.black,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 5),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  })
                              : ListView.separated(
                                  shrinkWrap: true,
                                  itemCount: _totallist.length,
                                  itemBuilder: (context, index) {
                                    return SizedBox(
                                      width: MediaQuery.of(context).size.width *
                                          0.9,
                                      child: SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.8,
                                        //height: MediaQuery.of(context).size.height * 0.9,
                                        child: GestureDetector(
                                          onTap: () {
                                            FocusScopeNode currentFocus =
                                            FocusScope.of(context);

                                            if (!currentFocus
                                                .hasPrimaryFocus) {
                                              currentFocus.unfocus();
                                            }
                                            showDialog(
                                                context: context,
                                                builder: (ctx) => Dialog(
                                                    backgroundColor:
                                                        Colors.transparent,
                                                    insetPadding:
                                                        const EdgeInsets
                                                                .fromLTRB(
                                                            0, 268, 0, 0),
                                                    child:
                                                        SingleChildScrollView(
                                                      child: Stack(
                                                        //overflow: Overflow.visible,
                                                        alignment: Alignment
                                                            .bottomCenter,
                                                        children: <Widget>[
                                                          Container(
                                                            width: MediaQuery.of(
                                                                        context)
                                                                    .size
                                                                    .width *
                                                                1,
                                                            height: MediaQuery.of(
                                                                        context)
                                                                    .size
                                                                    .height *
                                                                0.8,
                                                            decoration: const BoxDecoration(
                                                                borderRadius: BorderRadius.only(
                                                                    topLeft: Radius
                                                                        .circular(
                                                                            20),
                                                                    topRight: Radius
                                                                        .circular(
                                                                            20)),
                                                                color: Colors
                                                                    .white),
                                                            padding:
                                                                const EdgeInsets
                                                                        .fromLTRB(
                                                                    20,
                                                                    30,
                                                                    20,
                                                                    20),
                                                            child: Column(
                                                              mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .start,
                                                              crossAxisAlignment: CrossAxisAlignment.center,
                                                              children: [
                                                                Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  children: [
                                                                    const Text(
                                                                        "Name:  ",
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                20,
                                                                            fontWeight: FontWeight
                                                                                .bold),
                                                                        textAlign:
                                                                            TextAlign.center),
                                                                    SizedBox(
                                                                      child: Text(
                                                                          _totallist[index]
                                                                              .name
                                                                              .toString(),
                                                                          style: const TextStyle(
                                                                              fontSize:
                                                                                  17),
                                                                          textAlign:
                                                                              TextAlign.center),
                                                                    ),
                                                                  ],
                                                                ),
                                                                const SizedBox(
                                                                    height: 5),
                                                                Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  children: [
                                                                    const Text(
                                                                        "Market Cap:  ",
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                20,
                                                                            fontWeight: FontWeight
                                                                                .bold),
                                                                        textAlign:
                                                                            TextAlign.center),
                                                                    Text(
                                                                        "\$" +
                                                                            _totallist[index]
                                                                                .market_cap
                                                                                .toString(),
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                17),
                                                                        textAlign:
                                                                            TextAlign.center),
                                                                  ],
                                                                ),
                                                                const SizedBox(
                                                                    height: 5),
                                                                Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  children: [
                                                                    const Text(
                                                                        "Volume 24h:  ",
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                20,
                                                                            fontWeight: FontWeight
                                                                                .bold),
                                                                        textAlign:
                                                                            TextAlign.center),
                                                                    Text(
                                                                        _totallist[index]
                                                                            .volume_24h
                                                                            .toString(),
                                                                        style: const TextStyle(
                                                                            fontSize:
                                                                                17),
                                                                        textAlign:
                                                                            TextAlign.center),
                                                                  ],
                                                                ),
                                                                const SizedBox(
                                                                    height: 5),
                                                                Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  children: const [
                                                                    Text(
                                                                        "Description:  ",
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                20,
                                                                            fontWeight: FontWeight
                                                                                .bold),
                                                                        textAlign:
                                                                            TextAlign.center),
                                                                  ],
                                                                ),
                                                                const SizedBox(
                                                                    height: 5),
                                                                Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                              .fromLTRB(
                                                                          5,
                                                                          0,
                                                                          5,
                                                                          0),
                                                                  child: Row(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .center,
                                                                    children: [
                                                                      Flexible(
                                                                        child:
                                                                            Align(
                                                                          child: Text(
                                                                              _totallist[index].content.toString(),
                                                                              style: const TextStyle(
                                                                                fontSize: 16,
                                                                              ),
                                                                              textAlign: TextAlign.justify),
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    )));
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.fromLTRB(
                                                15, 0, 15, 0),
                                            child: Card(
                                              elevation: 2,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(20.0),
                                              ),
                                              color: Colors.white,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                        20, 10, 0, 0),
                                                child: Column(
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        const Text(
                                                          'Name:',
                                                          style: TextStyle(
                                                            fontSize: 20,
                                                            color: Colors.black,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 15),
                                                        SizedBox(
                                                          width: MediaQuery.of(
                                                                      context)
                                                                  .size
                                                                  .width *
                                                              0.6,
                                                          child: Text(
                                                            _totallist[index]
                                                                .name
                                                                .toString(),
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 20,
                                                              color:
                                                                  Colors.black,
                                                            ),
                                                            textAlign: TextAlign
                                                                .center,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const Divider(height: 15),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        const Text(
                                                          'Market Cap:',
                                                          style: TextStyle(
                                                            fontSize: 20,
                                                            color: Colors.black,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 15),
                                                        Flexible(
                                                          child: Text(
                                                            "\$" +
                                                                _totallist[index]
                                                                    .market_cap
                                                                    .toString(),
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 20,
                                                              color: Colors.black,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 5),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                            separatorBuilder: (context, index) {
                                if (index == 6 && index != 0) {
                                  return SizedBox(
                                    width: MediaQuery.of(context)
                                        .size
                                        .width *
                                        1,
                                    height: MediaQuery.of(context)
                                        .size
                                        .height *
                                        0.07,
                                    child: AdWidget(
                                        ad: BAd..load(),
                                        key: UniqueKey()),
                                  );
                                }
                              return SizedBox();
                            },
                          ),
                    ),
            ],
          )),
        ),
      ),
    );
  }
}

class AppBarButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const AppBarButton({Key? key, required this.icon, required this.onPressed})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration:
          const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
      child: IconButton(
        icon: Icon(icon),
        onPressed: onPressed,
      ),
    );
  }
}

//Spinkit flutter
class Loading extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height * 0.6,
      color: Colors.transparent,
      child: Center(
        child: SpinKitFadingCircle(
          color: Colors.black,
          size: 70.0,
        ),
      ),
    );
  }
}
