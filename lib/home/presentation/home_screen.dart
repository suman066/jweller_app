import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:rb_jewellers/app/domain/core/constants.dart';
import 'package:rb_jewellers/app/presentation/widgets/app_button_widget.dart';
import 'package:rb_jewellers/app/presentation/widgets/app_dialogs.dart';
import 'package:rb_jewellers/app/presentation/widgets/app_text_field.dart';
import 'package:rb_jewellers/authentication/domain/user.dart';
import 'package:rb_jewellers/authentication/presentation/widget/phone_number_form.dart';
import 'package:rb_jewellers/home/infrastructure/home_repository.dart';
import 'package:rb_jewellers/home/presentation/gold_price_view.dart';
import 'package:rb_jewellers/investements/presentation/investment_screen.dart';
import 'package:rb_jewellers/products/application/bloc/product_bloc.dart';
import 'package:rb_jewellers/products/infrastructure/product_repository.dart';
import 'package:rb_jewellers/products/presentation/search_screen.dart';
import 'package:rb_jewellers/profile/presentation/screen/guestProfile_screen.dart';
import 'package:rb_jewellers/profile/presentation/screen/profile_view_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import '../../calculator/application/bloc/calculator_bloc.dart';
import '../../calculator/infrastructure/gold_repository.dart';
import '../../calculator/presentation/calculator_screen.dart';
import '../../products/presentation/product_category_grid_view.dart';
import '../../profile/application/bloc/profile_bloc.dart';
import '../../profile/presentation/screen/contact_screen.dart';
import '../application/bloc/home_bloc.dart';
import '../domain/events.dart';
import '../infrastructure/EventsRepository.dart';
import 'WishList.dart';
import 'banner_widget.dart';
import 'coupons_screen.dart';
import 'notification_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<ProfileBloc>().add(const ProfileEvent.getUser());
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              HomeBloc(HomeRepository())..add(const HomeEvent.getBanners()),
        ),
        BlocProvider(
          create: (context) => ProductBloc(ProductRepository())
            ..add(const ProductEvent.getProductCategories()),
        ),
        BlocProvider(
          create: (context) => CalculatorBloc(GoldRepository())
            ..add(const CalculatorEvent.getGoldPrice()),
        ),
      ],
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: Size(
            screenWidth,
            60,
          ),
          child: HomeScreenAppBar(),
        ),
        body: const NavScreens(),
        bottomNavigationBar: const BottomNavBarWidget(),
      ),
    );
  }
}

class HomeScreenAppBar extends StatelessWidget {
  HomeScreenAppBar({
    super.key,
    this.isFromHome = true,
    this.title,
  });

  final bool isFromHome;
  final String? title;
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final productBloc = BlocProvider.of<ProductBloc>(context);
        return AppBar(
          backgroundColor: isFromHome ? backgroundColor : secondaryColor,
          leading: !isFromHome
              ? Material(
                  color: secondaryColor,
                  child: InkWell(
                    onTap: () {
                      Get.back();
                    },
                    child: Icon(
                      Icons.arrow_back_ios,
                      color: primaryColor,
                    ),
                  ),
                )
              : null,
          actions: [
            if (isFromHome)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image.asset('assets/logo/LOGO.png'),
              ),
            if (!state.isSearching) ...[
              if (title != null)
                Padding(
                  padding: const EdgeInsets.only(left: 50),
                  child: Text(
                    title!,
                    style: titleText,
                  ),
                ),
              const Spacer(),
            ],

            state.isSearching
                ? Expanded(
                    child: AppTextField(
                    controller: _searchController,
                    onChangedCallBack: (text) {
                      productBloc.add(
                        ProductEvent.search(text),
                      );
                    },
                    suffixWidget: IconButton(
                      onPressed: () {
                        _searchController.clear();
                        productBloc.add(
                          const ProductEvent.search(''),
                        );
                        // context.read<HomeBloc>().add(
                        //       const HomeEvent.isSearching(),
                        //     );
                      },
                      icon: Icon(
                        Icons.close,
                        color: primaryAccentColor,
                        size: 30,
                      ),
                    ),
                  ))
                : Container(),
            // if (!state.isSearching)
            IconButton(
              onPressed: () {
                _searchController.clear();
                productBloc.add(
                  const ProductEvent.search(''),
                );
                context.read<HomeBloc>().add(const HomeEvent.isSearching());
              },
              icon: Icon(
                state.isSearching ? Icons.close : Icons.search,
                color: primaryColor,
                size: 30,
              ),
            ),
            IconButton(
              onPressed: () {
                Get.to(
                      () => CouponsScreen(userId : AppUser.uniqueId, code : AppUser.couponCode, couponRedeemed: AppUser.couponRedeemed ?? true ? 'Redeemed' : 'Available'),
                );
                /*AppDialogs.setMessageDialog(
                  '${AppUser.couponCode}',
                  buttonText: AppUser.couponRedeemed ?? true ? 'Redeemed' : 'Redeem',
                  buttonCallBack: () {
                    final profileBloc = BlocProvider.of<ProfileBloc>(context);
                    profileBloc.add(
                      const ProfileEvent.getUser(),
                    );
                  },
                  isCouponCard: true,
                );*/
              },
              icon: Icon(
                Icons.discount,
                color: primaryColor,
                size: 24,
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            InkWell(
              onTap: () async {
                Get.to(
                  () => WishList(
                    productBloc: productBloc,
                  ),
                );
              },
              child: Image.asset(
                'assets/icons/ic_heart_fill.png',
                width: 22,
                height: 22,
                color: Colors.white,
              ),
            ),

            const SizedBox(
              width: 20,
            ),
            InkWell(
              onTap: () async {
                Get.to(
                  () => NotificationScreen(),
                );
              },
              child: Image.asset(
                'assets/icons/ic_notification_bell.png',
                width: 22,
                height: 22,
                color: Colors.white,
              ),
            ),
            const SizedBox(
              width: 20,
            )
          ],
        );
      },
    );
  }
}

class NavScreens extends StatefulWidget {
  const NavScreens({
    super.key,
  });

  @override
  State<NavScreens> createState() => _NavScreensState();
}

class _NavScreensState extends State<NavScreens> {
  var userrrr;

  callUSer() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    userrrr = prefs.get("isAnonymous");
    print("userhome--------->>>>>>>>>>>${userrrr}");

    if (userrrr == null || userrrr == false) {
      // final AuthService _auth = AuthService();
      // final user = await _auth.getCurrentUser()!.uid;
      //
      // print('uid >> ${user}');
      // FirebaseMessaging messaging = FirebaseMessaging.instance;
      // String? token = await messaging.getToken();
      // print('token >> ${token}');
      // CollectionReference products = FirebaseFirestore.instance.collection('user_tokens');
      // await products.add({
      //   'userId': user.toString(),
      //   'fcmToken': token,
      //   'lastUpdated': DateTime.now(),
      // });

      bool newUser = true;
      final AuthService _auth = AuthService();
      final user = await _auth.getCurrentUser()!.uid;
      final collection = FirebaseFirestore.instance.collection('user_tokens');

      final snapshot = await collection.get();

      print('user >> ${user}');
      // print('snapshot.docs >> ${snapshot.docs}');
      // for (var doc in snapshot.docs) {
      //   final data = doc.data();
      //   final userId = data['userId'];
      //
      //   FirebaseMessaging messaging = FirebaseMessaging.instance;
      //   String? token = await messaging.getToken();
      //   print("token $token");
      //   // await products.add({
      //   //   'userId': user,
      //   //   'fcmToken': token,
      //   //   'lastUpdated': DateTime.now(),
      //   // });
      //
      //   print('-------------- check userId --------------');
      //   print('userId $userId');
      //   print('user $user');
      //   if (userId == user) {
      //     print('equals check');
      //     await collection.doc(userId).update({
      //       'userId': user,
      //       'fcmToken': token,
      //       'lastUpdated': DateTime.now(),
      //     });
      //     print('update fcm');
      //     newUser = false;
      //     // print('✅ Deleted document with ID: ${doc.id}');
      //   }
      // }
      // print('newUser 1 >> ${newUser}');
      // if (newUser) {
      //   final AuthService _auth = AuthService();
      //   final user = await _auth.getCurrentUser()!.uid;
      //
      //   print('newUser 2 >> ${newUser}');
      //   print('uid >> ${user.toString()}');
      //   FirebaseMessaging messaging = FirebaseMessaging.instance;
      //   String? token = await messaging.getToken();
      //   print('token >> ${token}');
      //   CollectionReference products =
      //       FirebaseFirestore.instance.collection('user_tokens');
      //   await products.add({
      //     'userId': user.toString(),
      //     'fcmToken': token,
      //     'lastUpdated': DateTime.now(),
      //   });
    // }
      CollectionReference products = FirebaseFirestore.instance.collection('user_tokens');

      QuerySnapshot snapshot1 = await products.where('userId', isEqualTo: user.toString()).get();

      if (snapshot1.docs.isNotEmpty) {
        String docId = snapshot1.docs.first.id;
        FirebaseMessaging messaging = FirebaseMessaging.instance;
        String? token = await messaging.getToken();
        await products.doc(docId).update({
          'fcmToken': token,
          'lastUpdated': DateTime.now(),
        });
        print('token update');
      } else {
        // If no document exists, create a new one
        // String docId = snapshot1.docs.first.id;
        FirebaseMessaging messaging = FirebaseMessaging.instance;
        String? token = await messaging.getToken();
        await products.add({
          'userId': user.toString(),
          'fcmToken': token,
          'lastUpdated': DateTime.now(),
        });
        print('token add');
      }
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    callUSer();
  }




  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        return Container(
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/bg_image.jpg'),
                opacity: .5,
                fit: BoxFit.cover,
              ),
            ),
            child: state.isSearching
                ? const SearchScreen()
                : state.selectedIndex == 0
                    ? const HomeWidget()
                    : state.selectedIndex == 1
                        ? const ProductCategoryGridView()
                        : state.selectedIndex == 2
                            ? const CalculatorScreen()
                            : state.selectedIndex == 3
                                ? userrrr == true
                                    ? GuestProfileViewScreen()
                                    : const InvestmentScreen()
                                : state.selectedIndex == 4
                                    ? userrrr == true
                                        ? GuestProfileViewScreen()
                                        : ProfileViewScreen()
                                    : ContactUsScreen());
      },
    );
  }
}

class BottomNavBarWidget extends StatelessWidget {
  const BottomNavBarWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        return BottomNavigationBar(
          backgroundColor: primaryColor,
          selectedItemColor: primaryAccentColor,
          unselectedItemColor: primaryAccentColor.shade300,
          unselectedLabelStyle: smallTextDark,
          iconSize: 30,
          elevation: 5,
          selectedFontSize: 0,
          unselectedFontSize: 0,
          items: const [
            BottomNavigationBarItem(
              activeIcon: NavBarItem(
                isActive: true,
                icon: Icons.home_outlined,
                label: 'Home',
              ),
              icon: NavBarItem(
                icon: Icons.home_outlined,
                label: 'Home',
              ),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              activeIcon: NavBarItem(
                isActive: true,
                icon: Icons.grid_view_outlined,
                label: 'Categories',
              ),
              icon: NavBarItem(
                icon: Icons.grid_view_outlined,
                label: 'Categories',
              ),
              label: 'Categories',
            ),
            BottomNavigationBarItem(
              activeIcon: NavBarItem(
                isActive: true,
                icon: Icons.calculate_outlined,
                label: 'Calculator',
              ),
              icon: NavBarItem(
                icon: Icons.calculate_outlined,
                label: 'Calculator',
              ),
              label: 'Calculator',
            ),
            BottomNavigationBarItem(
              activeIcon: NavBarItem(
                isActive: true,
                icon: Icons.account_balance_wallet_outlined,
                label: 'Plans',
              ),
              icon: NavBarItem(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Plans',
              ),
              label: 'Plans',
            ),
            BottomNavigationBarItem(
              activeIcon: NavBarItem(
                isActive: true,
                icon: Icons.person_outline,
                label: 'Profile',
              ),
              icon: NavBarItem(
                icon: Icons.person_outline,
                label: 'Profile',
              ),
              label: 'Profile',
            ),
            BottomNavigationBarItem(
              activeIcon: NavBarItem(
                isActive: true,
                icon: Icons.contact_emergency,
                label: 'Contact us',
              ),
              icon: NavBarItem(
                icon: Icons.contact_emergency,
                label: 'Contact us',
              ),
              label: 'Contact us',
            ),
          ],
          type: BottomNavigationBarType.fixed,

          currentIndex: state.selectedIndex,
          // Keep track of the selected index
          onTap: (int index) {
            context.read<HomeBloc>().add(HomeEvent.selectedIndex(index));
            if (index == 2) {
              context
                  .read<CalculatorBloc>()
                  .add(const CalculatorEvent.calculateGoldPrice(''));
              context
                  .read<CalculatorBloc>()
                  .add(const CalculatorEvent.calculateGoldQuantity(''));
            }
          },
        );
      },
    );
  }
}

class NavBarItem extends StatelessWidget {
  const NavBarItem({
    super.key,
    required this.icon,
    required this.label,
    this.isActive = false,
  });

  final bool isActive;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        SizedBox(
          height: 70,
          width: screenWidth / 5,
        ),
        // Curved bar above the icon
        if (isActive)
          Container(
            width: 50, // Width of the curved bar
            height: 10, // Height of the curved bar
            decoration: BoxDecoration(
              color: backgroundColor, // Color of the curved bar
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(20), // Adjust for curvature
              ),
            ),
          ),
        // Icon
        Positioned(
          bottom: 12,
          top: 0,
          child: Icon(
            icon,
            color: isActive ? secondaryAccentColor : null,
          ),
          // Image.asset(
          //   'assets/icons/$icon',
          //   width: 30,
          // ),
        ),
        Positioned(
          bottom: 4,
          child: Text(
            label,
            style: isActive
                ? smallTextBold.copyWith(
                    color: secondaryAccentColor,
                  )
                : smallTextDark,
          ),
        )
      ],
    );
  }
}

class HomeWidget extends StatefulWidget {
  const HomeWidget({
    super.key,
  });

  @override
  State<HomeWidget> createState() => _HomeWidgetState();
}

class _HomeWidgetState extends State<HomeWidget> {
  // late Timer _timer;
  Duration _remaining = Duration.zero;
  VideoPlayerController? _controller;

  late final DateTime expiryDate;

  @override
  void initState() {
    super.initState();
    getDataFromFirebase(context);
    requestNotificationPermission(context);
  }

  Future<void> requestNotificationPermission(BuildContext context) async {
    // PermissionStatus status = await Permission.location.request();
    Map<Permission, PermissionStatus> statuses =
        await [Permission.notification].request();

    // Handle Notification Permission
    if (statuses[Permission.notification]!.isGranted) {
      print("✅ Notification permission granted!");
      Get.back();
    } else if (statuses[Permission.notification]!.isDenied) {
      print("❌ Notification permission denied! Requesting again...");
      // requestPermissions(); // Request again
    } else if (statuses[Permission.notification]!.isPermanentlyDenied) {
      print(
          "⚠️ Notification permission permanently denied! Redirecting to settings...");
      openAppSettings();
    }
  }

  @override
  void dispose() {
    if (_controller != null) {
      if (_controller!.value.isInitialized && _controller!.value.isPlaying) {
        _controller!.dispose();
      }
    }
    super.dispose();
  }

  String formatDuration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    // return "$days days $hours hrs $minutes min $seconds sec";
    return "$days days $hours hrs $minutes min";
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          final productBloc = BlocProvider.of<ProductBloc>(context);
          return RefreshIndicator(
            onRefresh: () async {
              productBloc.add(const ProductEvent.getProductCategories());
              // return Future.value();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  thickSpace,
                  const BannerWidget(),
                  thickSpace,
                  thickSpace,
                  thickSpace,
                  const GoldPriceBannerHome(
                    isFromHome: true,
                  ),
                  thickSpace,
                  thickSpace,
                  SizedBox(
                    width: screenWidth,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          height: 40,
                          //  width: screenWidth / 2 - 24,
                          margin: const EdgeInsets.only(left: 10, right: 10),
                          padding: const EdgeInsets.only(left: 10, right: 10),
                          child: AppButtonWidget(
                            color: state.selectedCategory == 'Gold'
                                ? secondaryColor
                                : primaryColor,
                            enableBorder:
                                state.selectedCategory == 'Gold' ? false : true,
                            borderRadius: 25,
                            buttonText: 'Gold',
                            textStyle: largeTextBold.copyWith(
                              color: state.selectedCategory == 'Gold'
                                  ? primaryColor
                                  : primaryAccentColor,
                            ),
                            onTap: () {
                              context.read<HomeBloc>().add(
                                  const HomeEvent.selectedCategory('Gold'));
                            },
                          ),
                        ),
                        Container(
                          height: 40,
                          //  width: screenWidth / 2 - 24,
                          margin: const EdgeInsets.only(left: 10, right: 10),
                          padding: const EdgeInsets.only(left: 10, right: 10),
                          child: AppButtonWidget(
                            color: state.selectedCategory == 'Diamond'
                                ? secondaryColor
                                : primaryColor,
                            buttonTextColor: state.selectedCategory == 'Diamond'
                                ? primaryColor
                                : primaryAccentColor,
                            enableBorder: state.selectedCategory == 'Diamond'
                                ? false
                                : true,
                            borderRadius: 25,
                            buttonText: 'Diamond',
                            textStyle: largeTextBold.copyWith(
                              color: state.selectedCategory == 'Diamond'
                                  ? primaryColor
                                  : primaryAccentColor,
                            ),
                            onTap: () {
                              context.read<HomeBloc>().add(
                                  const HomeEvent.selectedCategory('Diamond'));
                            },
                          ),
                        ),
                        Container(
                          height: 40,
                          //  width: screenWidth / 2 - 24,
                          margin: const EdgeInsets.only(left: 10, right: 10),
                          padding: const EdgeInsets.only(left: 10, right: 10),
                          child: AppButtonWidget(
                            color: state.selectedCategory == 'Silver'
                                ? secondaryColor
                                : primaryColor,
                            buttonTextColor: state.selectedCategory == 'Silver'
                                ? primaryColor
                                : primaryAccentColor,
                            enableBorder: state.selectedCategory == 'Silver'
                                ? false
                                : true,
                            borderRadius: 25,
                            buttonText: 'Silver',
                            textStyle: largeTextBold.copyWith(
                              color: state.selectedCategory == 'Silver'
                                  ? primaryColor
                                  : primaryAccentColor,
                            ),
                            onTap: () {
                              context.read<HomeBloc>().add(
                                  const HomeEvent.selectedCategory('Silver'));
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  ProductCategoryGridView(
                    isFromHome: true,
                    sexCategory: state.selectedCategory,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showImagePopup(BuildContext context, Duration remaining, Eventss last) {
    print('_showImagePopup');
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismiss on outside tap
      barrierColor: Colors.black.withOpacity(0.5), // Background overlay color
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: Colors.white, // Dialog background
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(last.name.toString(),
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(formatDuration(remaining),
                    style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 20),
                last.graphicType.toString() == 'Video'
                    ? SizedBox(
                        width: MediaQuery.of(context).size.width / 1.2,
                        height: MediaQuery.of(context).size.height / 1.5,
                        child: ClipRRect(
                            borderRadius:
                                BorderRadius.all(Radius.circular(16.0)),
                            child: VideoPlayer(_controller!)),
                      )
                    : SizedBox(
                        width: MediaQuery.of(context).size.width / 1.2,
                        height: MediaQuery.of(context).size.height / 1.5,
                        child: ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(16.0)),
                          child: Image.network(
                            last.imageLink,
                            fit: BoxFit.fill,
                            errorBuilder: (context, error, stackTrace) {
                              return Text("⚠️ Failed to load image");
                            },
                          ),
                        ),
                      ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text("Close",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showVideoPopup(BuildContext context, Duration remaining, Eventss last) {
    print('_showVideoPopup');
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismiss on outside tap
      barrierColor: Colors.black.withOpacity(0.5), // Background overlay color
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: Colors.white, // Dialog background
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(last.name.toString(),
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(formatDuration(remaining),
                    style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 20),
                last.graphicType.toString() == 'Video'
                    ? SizedBox(
                        width: MediaQuery.of(context).size.width / 1.2,
                        height: MediaQuery.of(context).size.height / 4,
                        child: ClipRRect(
                            borderRadius:
                                BorderRadius.all(Radius.circular(16.0)),
                            child: VideoPlayer(_controller!)),
                      )
                    : Container(),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () {
                    if (_controller!.value.isInitialized &&
                        _controller!.value.isPlaying) {
                      _controller!.pause();
                      Navigator.of(context).pop();
                    }
                  },
                  child: const Text("Close",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void getDataFromFirebase(BuildContext context) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    bool? isPopup = prefs.getBool("isPopup");
    if (isPopup!) {
      EventRepository repo = EventRepository();

      List<Eventss> events = await repo.fetchEvents();

      if (!mounted) return;
      if (events.last.graphicType.toString() == 'Video') {
        // for video
        _controller = VideoPlayerController.network(
          events.last.videoLink.toString(),
        )..initialize().then((_) {
            if (!mounted) return;
            setState(() {});
            _controller!.play();
            _controller!.setLooping(true);
          });
      }
      // count down
      expiryDate = DateTime.parse(events.last.expDate.toString());
      // _calculateRemaining();
      final now = DateTime.now();
      final difference = expiryDate.difference(now);

      _remaining = difference.isNegative ? Duration.zero : difference;

      // _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      //   _calculateRemaining();
      // });

      if (!mounted) return;
      if (events.last.graphicType.toString() == 'Video') {
        _showVideoPopup(context, _remaining, events.last);
      } else {
        _showImagePopup(context, _remaining, events.last);
      }

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setBool("isPopup", false);
    }
  }

// _imagefromGallery(context, HomeBloc homeBloc) async {
//   final ImagePicker picker = ImagePicker();

//   final XFile? image = await picker.pickImage(source: ImageSource.gallery);
//   if (image != null) {
//     File file = File(image.path);
//     homeBloc.add(HomeEvent.uploadBanner(file));
//   }
//   Get.back();
// }

// _imagefromCamera(context, HomeBloc homeBloc) async {
//   final ImagePicker picker = ImagePicker();
//   final XFile? photo = await picker.pickImage(source: ImageSource.camera);
//   if (photo != null) {
//     File file = File(photo.path);
//     homeBloc.add(HomeEvent.uploadBanner(file));
//   }
//   Get.back();
// }

// _showpicker(context, HomeBloc homeBloc) {
//   showModalBottomSheet(
//       shape:
//           RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
//       backgroundColor: primaryBGColor,
//       context: context,
//       builder: (context) {
//         return SizedBox(
//           height: 100,
//           child: Padding(
//             padding: const EdgeInsets.all(15.0),
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Column(
//                   children: [
//                     SizedBox(width: screenWidth * 0.1),
//                     CircleAvatar(
//                       radius: 24,
//                       backgroundColor: primaryColor,
//                       child: IconButton(
//                         onPressed: () {
//                           _imagefromCamera(context, homeBloc);
//                         },
//                         icon: const Icon(Icons.camera_alt_rounded,
//                             color: Colors.black54),
//                         iconSize: 30,
//                       ),
//                     ),
//                     Text(
//                       "Camera",
//                       style: standardText.copyWith(color: primaryColor),
//                     ),
//                   ],
//                 ),
//                 SizedBox(width: screenWidth * 0.08),
//                 Column(
//                   children: [
//                     CircleAvatar(
//                       radius: 24,
//                       backgroundColor: primaryColor,
//                       child: IconButton(
//                         onPressed: () {
//                           _imagefromGallery(context, homeBloc);
//                         },
//                         icon: const Icon(Icons.photo),
//                         color: Colors.black54,
//                         iconSize: 30,
//                       ),
//                     ),
//                     Text(
//                       "Gallery",
//                       style: standardText.copyWith(color: primaryColor),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         );
//       });
// }
}
