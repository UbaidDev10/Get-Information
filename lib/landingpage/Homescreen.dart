import 'package:flutter/material.dart';
import 'package:tab_tester/screens/firstpage.dart';
import 'package:tab_tester/screens/secondpage.dart';
import 'package:tab_tester/screens/thirdpage.dart';
import 'package:tab_tester/screens/fourthpage.dart';

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {


  @override
  Widget build(BuildContext context) {
    return Scaffold(

      endDrawer: ClickDrawer(),
      body: DefaultTabController(
        length: 4,
        child: Scaffold(
          backgroundColor: Colors.grey[200],
          bottomNavigationBar: menu(),
          body: TabBarView(
            children: [
              Container(
                  width: MediaQuery
                      .of(context)
                      .size
                      .width * 1,
                  height: MediaQuery
                      .of(context)
                      .size
                      .height * 1,
                  child: const FirstPage()),
              Container(
                  width: MediaQuery
                      .of(context)
                      .size
                      .width * 1,
                  height: MediaQuery
                      .of(context)
                      .size
                      .height * 1,
                  child: const SecondPage()),
              Container(
                  width: MediaQuery
                      .of(context)
                      .size
                      .width * 1,
                  height: MediaQuery
                      .of(context)
                      .size
                      .height * 1,
                  child: const ThirdPage()),
              Container(
                  width: MediaQuery
                      .of(context)
                      .size
                      .width * 1,
                  height: MediaQuery
                      .of(context)
                      .size
                      .height * 1,
                  child: const FourthPage()),
            ],
          ),
        ),
      ),
    );
  }

  Widget menu() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30), topRight: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.transparent,
          ),
        ],
      ),
      width: MediaQuery
          .of(context)
          .size
          .width * 1,
      height: MediaQuery
          .of(context)
          .size
          .height * 0.11,
      //showTabs ?
      child: const TabBar(
        indicatorWeight: 2,
        labelColor: Colors.black,
        unselectedLabelColor: Colors.grey,
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding: EdgeInsets.all(10.0),
        indicatorColor: Colors.white,
        tabs: [
          Tab(
            child: Text(
              'Investing',
              style: TextStyle(fontSize: 8.2),
            ),
            // text: "Investing",
            iconMargin: EdgeInsets.all(8),
            icon: CircleAvatar(
              backgroundImage: AssetImage(
                'lib/assets/images/investing.png',
              ),
              backgroundColor: Colors.white,
              radius: 20,
            ),
          ),
          Tab(
            child: Text(
              'Discover Trend',
              style: TextStyle(fontSize: 8.2),
            ),
            // text: "Investing",
            iconMargin: EdgeInsets.all(8),
            icon: CircleAvatar(
              backgroundImage: AssetImage('lib/assets/images/discover.png'),
              backgroundColor: Colors.white,
              radius: 20,
            ),
          ),
          Tab(
            child: Text(
              'Coin Category',
              style: TextStyle(fontSize: 8.2),
            ),
            // text: "Investing",
            iconMargin: EdgeInsets.all(8),
            icon: CircleAvatar(
              backgroundImage: AssetImage('lib/assets/images/coin.png'),
              backgroundColor: Colors.white,
              radius: 20,
            ),
          ),
          Tab(
            child: Flexible(
              child: Text(
                "Upcoming IPO's",
                style: TextStyle(fontSize: 8.2),
              ),
            ),
            // text: "Investing",
            iconMargin: EdgeInsets.all(8),
            icon: CircleAvatar(
              backgroundImage: AssetImage('lib/assets/images/ipo.png'),
              backgroundColor: Colors.white,
              radius: 20,
            ),
          ),
        ],
      ),
      //: null
    );
  }
}

class ClickDrawer extends StatefulWidget {
  const ClickDrawer({Key? key}) : super(key: key);

  @override
  _ClickDrawerState createState() => _ClickDrawerState();
}

class _ClickDrawerState extends State<ClickDrawer> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30), topRight: Radius.circular(30)),
          ),
          width: MediaQuery
              .of(context)
              .size
              .width * .7,
          height: MediaQuery
              .of(context)
              .size
              .height * 1,
          child: Drawer(
            elevation: 10,
            backgroundColor: Colors.blue[400],
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  const Text(
                    'GTE',
                    style: TextStyle(
                      fontFamily: 'logo',
                      color: Colors.white,
                      fontSize: 60,
                    ),
                  ),
                  const SizedBox(height: 70),
                  SizedBox(
                    width: 300,
                    height: 50,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: const [
                        Image(
                          image: AssetImage(
                            'lib/assets/images/feedback.png',
                          ),
                          width: 40,
                          height: 40,
                          color: Colors.white,
                        ),
                        Text(
                          'Feedback',
                          style: TextStyle(color: Colors.white, fontSize: 24),
                        )
                      ],
                    ),
                  ),
                  const Divider(height: 20, color: Colors.white, thickness: 1),
                  SizedBox(
                    width: 300,
                    height: 50,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: const [
                        Image(
                          image: AssetImage(
                            'lib/assets/images/about.png',
                          ),
                          width: 40,
                          height: 40,
                          color: Colors.white,
                        ),
                        Text(
                          'About Us',
                          style: TextStyle(color: Colors.white, fontSize: 24),
                        )
                      ],
                    ),
                  ),
                  const Divider(height: 20, color: Colors.white, thickness: 1),
                  SizedBox(
                    width: 300,
                    height: 50,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: const [
                        Image(
                          image: AssetImage(
                            'lib/assets/images/contact.png',
                          ),
                          width: 40,
                          height: 40,
                          color: Colors.white,
                        ),
                        Text(
                          'Contact Us',
                          style: TextStyle(color: Colors.white, fontSize: 24),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 50),
                  const Text(
                    'Version 3.6.78.266',
                    style: TextStyle(fontSize: 22, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'GTE |All rights reserved| 2021',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 140),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
