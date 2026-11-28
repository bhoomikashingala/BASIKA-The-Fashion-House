//
// import 'dart:async';
//
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
//
// class HomeBannerSlider extends StatefulWidget {
//   final FirebaseFirestore firestore;
//   final List<String> categories;
//   final ValueChanged<String> onCategoryTap;
//
//   const HomeBannerSlider({
//     super.key,
//     required this.firestore,
//     required this.categories,
//     required this.onCategoryTap,
//   });
//
//   @override
//   State<HomeBannerSlider> createState() => _HomeBannerSliderState();
// }
//
// class _HomeBannerSliderState extends State<HomeBannerSlider> {
//   static const Color gold = Color(0xFFC6A15B);
//
//   late final PageController _bannerController;
//
//   final ValueNotifier<int> _currentBannerNotifier =
//   ValueNotifier<int>(0);
//
//   Timer? _bannerTimer;
//
//   int _bannerCount = 0;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _bannerController = PageController(
//       viewportFraction: 0.94,
//     );
//
//     _bannerTimer = Timer.periodic(
//       const Duration(seconds: 4),
//           (timer) {
//         if (!mounted ||
//             !_bannerController.hasClients ||
//             _bannerCount <= 1) {
//           return;
//         }
//
//         final nextPage =
//             (_currentBannerNotifier.value + 1) % _bannerCount;
//
//         _bannerController.animateToPage(
//           nextPage,
//           duration: const Duration(milliseconds: 600),
//           curve: Curves.easeInOut,
//         );
//       },
//     );
//   }
//
//   @override
//   void dispose() {
//     _bannerTimer?.cancel();
//     _bannerController.dispose();
//     _currentBannerNotifier.dispose();
//
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
//       stream: widget.firestore.collection('banners').snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.hasError) {
//           return Container(
//             height: 150,
//             alignment: Alignment.center,
//             child: Text(
//               'Banner Error: ${snapshot.error}',
//               style: const TextStyle(color: Colors.red),
//             ),
//           );
//         }
//
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const SizedBox(
//             height: 190,
//             child: Center(
//               child: CircularProgressIndicator(color: gold),
//             ),
//           );
//         }
//
//         final List<Map<String, dynamic>> banners =
//             snapshot.data?.docs
//                 .map((doc) => doc.data())
//                 .where((data) {
//               final imageUrl =
//                   data['imageUrl']?.toString().trim() ?? '';
//
//               return data['isActive'] == true &&
//                   imageUrl.startsWith('http');
//             })
//                 .toList() ??
//                 [];
//
//         banners.sort((a, b) {
//           final orderA = (a['sortOrder'] as num?)?.toInt() ?? 0;
//           final orderB = (b['sortOrder'] as num?)?.toInt() ?? 0;
//
//           return orderA.compareTo(orderB);
//         });
//
//         _bannerCount = banners.length;
//
//         if (_currentBannerNotifier.value >= _bannerCount) {
//           _currentBannerNotifier.value = 0;
//
//           if (_bannerController.hasClients) {
//             _bannerController.jumpToPage(0);
//           }
//         }
//
//         if (banners.isEmpty) {
//           return Container(
//             height: 150,
//             width: double.infinity,
//             decoration: BoxDecoration(
//               color: const Color(0xFF24221E),
//               borderRadius: BorderRadius.circular(18),
//               border: Border.all(
//                 color: gold.withOpacity(0.5),
//               ),
//             ),
//             child: const Center(
//               child: Text(
//                 'No active banners available',
//                 style: TextStyle(color: gold),
//               ),
//             ),
//           );
//         }
//
//         return Column(
//           children: [
//             SizedBox(
//               height: 200,
//               child: PageView.builder(
//                 controller: _bannerController,
//                 itemCount: banners.length,
//                 onPageChanged: (index) {
//                   _currentBannerNotifier.value = index;
//                 },
//                 itemBuilder: (context, index) {
//                   final banner = banners[index];
//
//                   final originalImageUrl =
//                   banner['imageUrl'].toString();
//
//                   final imageUrl =
//                   originalImageUrl.contains('res.cloudinary.com')
//                       ? originalImageUrl.replaceFirst(
//                     '/upload/',
//                     '/upload/f_auto,q_auto,w_1200,c_limit/',
//                   )
//                       : originalImageUrl;
//
//                   return Container(
//                     margin: const EdgeInsets.symmetric(
//                       horizontal: 6,
//                       vertical: 7,
//                     ),
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(18),
//                       border: Border.all(
//                         color: gold.withOpacity(0.65),
//                         width: 1,
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: gold.withOpacity(0.15),
//                           blurRadius: 14,
//                           offset: const Offset(0, 5),
//                         ),
//                       ],
//                     ),
//                     clipBehavior: Clip.antiAlias,
//                     child: GestureDetector(
//                       onTap: () {
//                         final category =
//                             banner['category']?.toString() ?? 'All';
//
//                         widget.onCategoryTap(category);
//                       },
//                       child: Stack(
//                         fit: StackFit.expand,
//                         children: [
//                           CachedNetworkImage(
//                             imageUrl: imageUrl,
//                             fit: BoxFit.cover,
//                             memCacheWidth: 1000,
//                             maxWidthDiskCache: 1200,
//                             fadeInDuration:
//                             const Duration(milliseconds: 250),
//                             placeholder: (context, url) {
//                               return Container(
//                                 color: const Color(0xFF24221E),
//                                 alignment: Alignment.center,
//                                 child: const CircularProgressIndicator(
//                                   color: gold,
//                                   strokeWidth: 2,
//                                 ),
//                               );
//                             },
//                             errorWidget: (context, url, error) {
//                               return Container(
//                                 color: const Color(0xFF24221E),
//                                 alignment: Alignment.center,
//                                 child: const Icon(
//                                   Icons.broken_image_outlined,
//                                   color: gold,
//                                   size: 40,
//                                 ),
//                               );
//                             },
//                           ),
//
//                           Positioned.fill(
//                             child: DecoratedBox(
//                               decoration: BoxDecoration(
//                                 gradient: LinearGradient(
//                                   begin: Alignment.bottomCenter,
//                                   end: Alignment.topCenter,
//                                   colors: [
//                                     Colors.black.withOpacity(0.75),
//                                     Colors.transparent,
//                                   ],
//                                   stops: const [0.0, 0.75],
//                                 ),
//                               ),
//                             ),
//                           ),
//
//                           Positioned(
//                             left: 16,
//                             right: 16,
//                             bottom: 16,
//                             child: Column(
//                               crossAxisAlignment:
//                               CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   banner['title']?.toString() ?? '',
//                                   maxLines: 1,
//                                   overflow: TextOverflow.ellipsis,
//                                   style: const TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 19,
//                                     fontWeight: FontWeight.bold,
//                                     fontFamily: 'serif',
//                                   ),
//                                 ),
//
//                                 const SizedBox(height: 5),
//
//                                 Text(
//                                   banner['subtitle']?.toString() ?? '',
//                                   maxLines: 1,
//                                   overflow: TextOverflow.ellipsis,
//                                   style: const TextStyle(
//                                     color: Colors.white70,
//                                     fontSize: 10,
//                                   ),
//                                 ),
//
//                                 const SizedBox(height: 9),
//
//                                 Text(
//                                   banner['buttonText']?.toString() ??
//                                       'EXPLORE COLLECTION',
//                                   style: const TextStyle(
//                                     color: Color(0xFFE8CD91),
//                                     fontSize: 9,
//                                     letterSpacing: 1.5,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//
//             const SizedBox(height: 8),
//
//             ValueListenableBuilder<int>(
//               valueListenable: _currentBannerNotifier,
//               builder: (context, currentPage, child) {
//                 return Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: List.generate(banners.length, (index) {
//                     final isSelected = currentPage == index;
//
//                     return AnimatedContainer(
//                       duration: const Duration(milliseconds: 300),
//                       margin: const EdgeInsets.symmetric(horizontal: 3),
//                       height: 5,
//                       width: isSelected ? 22 : 6,
//                       decoration: BoxDecoration(
//                         color: isSelected
//                             ? gold
//                             : gold.withOpacity(0.30),
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     );
//                   }),
//                 );
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
