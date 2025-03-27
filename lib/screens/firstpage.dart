import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:tab_tester/landingpage/Homescreen.dart';
import 'package:http/http.dart' as http;

class FirstPage extends StatefulWidget {
  const FirstPage({Key? key}) : super(key: key);


  @override
  _FirstPageState createState() => _FirstPageState();
}

class IPO {
  final String? name;
  final num? total_holdings;
  final num? total_current_value_usd;
  final String? country;

  const IPO({
    required this.name,
    required this.total_holdings,
    required this.total_current_value_usd,
    required this.country,
  });

  factory IPO.fromJson(Map<String, dynamic> json) {
    return IPO(
        name: json['name'] as String,
        total_holdings: json['total_holdings'] as num?,
        total_current_value_usd: json['total_current_value_usd'] as num?,
        country: json['country'] as String?);
  }
}

class _FirstPageState extends State<FirstPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  List<IPO> _postList = <IPO>[];
  List<IPO> _totallist = <IPO>[];
  List<IPO> _searchResult = [];
  bool loading = false;
  var ranpos;
  Future<List<IPO>> fetchIPO() async {
    _postList = [];

    final response = await http.get(Uri.parse(
        "https://api.coingecko.com/api/v3/companies/public_treasury/bitcoin"));

    if (response.statusCode == 200) {
      // If the call to the server was successful, parse the JSON
      List<dynamic> values = <dynamic>[];
      values = json.decode(response.body)['companies'];
      // print(
      //   'Total data fetched for First page API ' + values.length.toString(),
      // );

      if (values.isNotEmpty) {
        print('Mapping data in list ' + values.length.toString());
        for (int i = 0; i < values.length; i++) {
          if (values[i] != null) {
            Map<String, dynamic> map = values[i];
            _postList.add(IPO.fromJson(map));
          }
        }
        // print('total post list records fetched: ' + _postList.length.toString());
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

      resizeToAvoidBottomInset: false,
      endDrawerEnableOpenDragGesture: false,
      endDrawer: ClickDrawer(),
      backgroundColor: Colors.grey[200],
      key: _scaffoldKey,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: AppBar(
          actions: [
            Container(
              margin: const EdgeInsets.fromLTRB(0, 10, 20, 0),
              child: Container(
                decoration: const BoxDecoration(
                    shape: BoxShape.circle, color: Colors.white),
                child: IconButton(
                    icon: Icon(Icons.more_horiz),
                    onPressed: () {
                      FocusScopeNode currentFocus = FocusScope.of(context);
                      if (!currentFocus.hasPrimaryFocus) {
                        currentFocus.unfocus();
                      }
                      _scaffoldKey.currentState?.openEndDrawer();
                    }),
              ),
            ),
          ],

          iconTheme: const IconThemeData(color: Colors.black),
          backgroundColor: Colors.grey[200],
          elevation: 0,
          title: Container(
            margin: const EdgeInsets.fromLTRB(10, 30, 0, 10),
            child: const Text(
              'Public Treasury',
              style: TextStyle(color: Colors.black, fontSize: 28),
            ),
          ),
          bottom: PreferredSize(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(25, 20, 0, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: const [
                    Text(
                      '(Investment of Big Companies)',
                      style: TextStyle(
                        fontSize: 22,
                      ),
                    ),
                  ],
                ),
              ),
              preferredSize: const Size.fromHeight(50)),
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
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(25, 10, 25, 5),
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 1,
                    // height: MediaQuery.of(context).size.height * 0.1,
                    child: TextField(
                      onChanged: filterSearchResults,
                      controller: controller,
                      decoration: InputDecoration(
                        //labelText: "Search through name",
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20.0)),
                        suffixIcon: const Icon(Icons.search),
                        hintText: 'Search through name',
                      ),
                    ),
                  ),
                ),
                loading
                    ? Loading()
                    : SizedBox(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: MediaQuery.of(context).size.height * 0.6,
                        child:
                            _searchResult.isNotEmpty ||
                                    controller.text.isNotEmpty
                                ? ListView.builder(
                                    shrinkWrap: true,
                                    itemCount: _searchResult.length,
                                    itemBuilder: (context, index) {
                                      return Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Text(
                                            (index + 1).toString() + '. ',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20),
                                          ),
                                          SizedBox(
                                            width: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.8,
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
                                                                0, 400, 0, 0),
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
                                                                    0.42,
                                                                decoration:
                                                                    const BoxDecoration(
                                                                        borderRadius:
                                                                            BorderRadius
                                                                                .only(
                                                                          topLeft:
                                                                              Radius.circular(20),
                                                                          topRight:
                                                                              Radius.circular(20),
                                                                        ),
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
                                                                          .spaceEvenly,
                                                                  children: [
                                                                    Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .center,
                                                                      children: const [
                                                                        Divider(
                                                                          height:
                                                                              30,
                                                                          thickness:
                                                                              7,
                                                                          color:
                                                                              Colors.black,
                                                                        )
                                                                      ],
                                                                    ),
                                                                    Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .center,
                                                                      children: [
                                                                        const SizedBox(
                                                                            width:
                                                                                20),
                                                                        SizedBox(
                                                                          width:
                                                                              MediaQuery.of(context).size.width * 0.6,
                                                                          child: Text(
                                                                              _searchResult[index].name.toString(),
                                                                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                                                              textAlign: TextAlign.center),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        const Text(
                                                                            "Name:  ",
                                                                            style:
                                                                                TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                                                            textAlign: TextAlign.center),
                                                                        Text(
                                                                            _searchResult[index]
                                                                                .name
                                                                                .toString(),
                                                                            style:
                                                                                const TextStyle(fontSize: 17),
                                                                            textAlign: TextAlign.center),
                                                                      ],
                                                                    ),
                                                                    Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        const Text(
                                                                            "Currency purchased:  ",
                                                                            style:
                                                                                TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                                                            textAlign: TextAlign.center),
                                                                        const SizedBox(
                                                                            width:
                                                                                5),
                                                                        Text(
                                                                            _searchResult[index]
                                                                                .country
                                                                                .toString(),
                                                                            style:
                                                                                const TextStyle(fontSize: 17),
                                                                            textAlign: TextAlign.center),
                                                                      ],
                                                                    ),
                                                                    Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        const Text(
                                                                            "Total Amount:  ",
                                                                            style:
                                                                                TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                                                            textAlign: TextAlign.center),
                                                                        Text(
                                                                            "\$" +
                                                                                _searchResult[index].total_current_value_usd.toString(),
                                                                            style: const TextStyle(fontSize: 17),
                                                                            textAlign: TextAlign.center),
                                                                      ],
                                                                    ),
                                                                    Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        const Text(
                                                                            "TotalHolding:  ",
                                                                            style:
                                                                                TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                                                            textAlign: TextAlign.center),
                                                                        Text(
                                                                            _searchResult[index]
                                                                                .total_holdings
                                                                                .toString(),
                                                                            style:
                                                                                const TextStyle(fontSize: 17),
                                                                            textAlign: TextAlign.center),
                                                                      ],
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        )));
                                              },
                                              child: Card(
                                                elevation: 2,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          20.0),
                                                ),
                                                color: Colors.white,
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(20),
                                                  child: Column(
                                                    children: [
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        children: [
                                                          Flexible(
                                                            child: Text(
                                                              _searchResult[
                                                                      index]
                                                                  .name
                                                                  .toString(),
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 20,
                                                                color: Colors
                                                                    .black,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  )
                                : ListView.separated(
                                    shrinkWrap: true,
                                    itemCount: _totallist.length,
                                    itemBuilder: (context, index) {
                                      return Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Text(
                                            (index + 1).toString() + '. ',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20),
                                          ),
                                          SizedBox(
                                            width: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.8,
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
                                                                0, 400, 0, 0),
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
                                                                    0.42,
                                                                decoration: const BoxDecoration(
                                                                    borderRadius: BorderRadius.only(
                                                                        topLeft:
                                                                            Radius.circular(
                                                                                20),
                                                                        topRight:
                                                                            Radius.circular(
                                                                                20)),
                                                                    color: Colors
                                                                        .white),
                                                                padding:
                                                                    const EdgeInsets
                                                                            .fromLTRB(
                                                                        40,
                                                                        0,
                                                                        40,
                                                                        20),
                                                                child: Column(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .spaceEvenly,
                                                                  children: [
                                                                    Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .center,
                                                                      children: const [
                                                                        Divider(
                                                                          height:
                                                                              30,
                                                                          thickness:
                                                                              7,
                                                                          color:
                                                                              Colors.black,
                                                                        )
                                                                      ],
                                                                    ),
                                                                    Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .center,
                                                                      children: [
                                                                        const SizedBox(
                                                                            width:
                                                                                20),
                                                                        SizedBox(
                                                                          width:
                                                                              MediaQuery.of(context).size.width * 0.6,
                                                                          child: Text(
                                                                              _totallist[index].name.toString(),
                                                                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                                                              textAlign: TextAlign.center),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        const Text(
                                                                            "Name:  ",
                                                                            style:
                                                                                TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                                                            textAlign: TextAlign.center),
                                                                        Text(
                                                                            _totallist[index]
                                                                                .name
                                                                                .toString(),
                                                                            style:
                                                                                const TextStyle(fontSize: 17),
                                                                            textAlign: TextAlign.center),
                                                                      ],
                                                                    ),
                                                                    Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        const Text(
                                                                            "Currency purchased:  ",
                                                                            style:
                                                                                TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                                                            textAlign: TextAlign.center),
                                                                        const SizedBox(
                                                                            width:
                                                                                5),
                                                                        Text(
                                                                            _totallist[index]
                                                                                .country
                                                                                .toString(),
                                                                            style:
                                                                                const TextStyle(fontSize: 17),
                                                                            textAlign: TextAlign.center),
                                                                      ],
                                                                    ),
                                                                    Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        const Text(
                                                                            "Total Amount:  ",
                                                                            style:
                                                                                TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                                                            textAlign: TextAlign.center),
                                                                        Text(
                                                                            "\$" +
                                                                                _totallist[index].total_current_value_usd.toString(),
                                                                            style: const TextStyle(fontSize: 17),
                                                                            textAlign: TextAlign.center),
                                                                      ],
                                                                    ),
                                                                    Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        const Text(
                                                                            "TotalHolding:  ",
                                                                            style:
                                                                                TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                                                            textAlign: TextAlign.center),
                                                                        Text(
                                                                            _totallist[index]
                                                                                .total_holdings
                                                                                .toString(),
                                                                            style:
                                                                                const TextStyle(fontSize: 17),
                                                                            textAlign: TextAlign.center),
                                                                      ],
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        )));
                                              },
                                              child: Card(
                                                elevation: 2,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          20.0),
                                                ),
                                                color: Colors.white,
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(20),
                                                  child: Column(
                                                    children: [
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        children: [
                                                          Flexible(
                                                            child: Text(
                                                              _totallist[index]
                                                                  .name
                                                                  .toString(),
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 20,
                                                                color: Colors
                                                                    .black,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                              separatorBuilder: (context, index) {
                                if (index == 3 && index != 0) {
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
            ),
          ),
        ),
      ),
    );
  }

}


//This is the class that is used to display the drawer icon
class AppBarButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  AppBarButton({Key? key, required this.icon, required this.onPressed})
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
