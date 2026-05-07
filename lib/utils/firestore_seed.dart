// firestore_seed.dart - UPDATED WITH SUBCATEGORIES
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'dart:math';

class FirestoreSeeder extends StatefulWidget {
  const FirestoreSeeder({super.key});

  @override
  State<FirestoreSeeder> createState() => _FirestoreSeederState();
}

class _FirestoreSeederState extends State<FirestoreSeeder>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  String _statusMessage = "Tap below to seed Firestore data";

  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _glowController =
    AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _glowAnimation =
        Tween<double>(begin: 0.2, end: 1.0).animate(_glowController);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  // Updated categories with subcategories
  final List<Map<String, dynamic>> categories = const [
    {
      "icon": "phone_iphone",
      "label": "Phones",
      "subcategories": ["Android Phones", "iOS Phones", "Accessories", "Refurbished Phones"]
    },
    {
      "icon": "watch",
      "label": "Watches",
      "subcategories": ["Men Watches", "Women Watches", "Analogue Watches", "Digital Watches", "Smart Watches"]
    },
    {
      "icon": "headphones",
      "label": "Audio",
      "subcategories": ["Headphones", "Speakers", "Earbuds", "Home Audio"]
    },
    {
      "icon": "tv",
      "label": "TVs",
      "subcategories": ["LED TVs", "OLED TVs", "QLED TVs", "Smart TVs"]
    },
    {
      "icon": "chair",
      "label": "Furniture",
      "subcategories": ["Sofas", "Chairs", "Tables", "Beds", "Storage Units"]
    },
    {
      "icon": "laptop_mac",
      "label": "Laptops",
      "subcategories": ["Gaming Laptops", "Business Laptops", "Ultrabooks", "2-in-1 Laptops"]
    },
    {
      "icon": "sports_esports",
      "label": "Gaming",
      "subcategories": ["Consoles", "Games", "Gaming Accessories", "VR Gear"]
    },
    {
      "icon": "brush",
      "label": "Beauty",
      "subcategories": ["Skincare", "Makeup", "Haircare", "Fragrances"]
    },
    {
      "icon": "camera_alt",
      "label": "Cameras",
      "subcategories": ["DSLR Cameras", "Mirrorless Cameras", "Action Cameras", "Camera Drones"]
    },
    {
      "icon": "lightbulb",
      "label": "Smart Home",
      "subcategories": ["Smart Lights", "Home Security", "Smart Appliances", "Voice Assistants"]
    },
    {
      "icon": "kitchen",
      "label": "Kitchen",
      "subcategories": ["Appliances", "Utensils", "Cookware", "Kitchen Storage"]
    },
    {
      "icon": "directions_bike",
      "label": "Sports",
      "subcategories": ["Fitness Equipment", "Outdoor Sports", "Indoor Games", "Team Sports"]
    },
    {
      "icon": "book",
      "label": "Books",
      "subcategories": ["Fiction", "Non-Fiction", "Comics", "Educational"]
    },
    {
      "icon": "toys",
      "label": "Toys",
      "subcategories": ["Kids Toys", "Puzzles", "Board Games", "Learning Toys"]
    },
    {
      "icon": "more_horiz",
      "label": "Others",
      "subcategories": ["Office Supplies", "Pet Supplies", "Travel Gear", "Miscellaneous"]
    },
  ];


// ALL subcategories with products including detailed descriptions
  final Map<String, Map<String, List<Map<String, dynamic>>>> subcategoriesProducts = const {
    "Phones": {
      "Android Phones": [
        {
          "name": "Galaxy S21",
          "price": "799",
          "image": "https://images.unsplash.com/photo-1611078485700-4b6c34c87e4d",
          "description": "Experience the pinnacle of Samsung innovation with the Galaxy S21. Featuring a stunning 6.2-inch Dynamic AMOLED display with 120Hz refresh rate, this flagship device delivers buttery-smooth scrolling and vibrant colors. Powered by the Snapdragon 888 processor with 8GB RAM, it handles multitasking effortlessly. The pro-grade triple camera system with 64MP telephoto lens captures stunning photos in any lighting condition. With 5G connectivity, all-day battery life, and wireless charging, the Galaxy S21 is your perfect everyday companion."
        },
        {
          "name": "OnePlus 9",
          "price": "699",
          "image": "https://images.unsplash.com/photo-1611078485700-4b6c34c87e4d",
          "description": "The OnePlus 9 combines flagship performance with exceptional value. Co-engineered with Hasselblad, the camera system delivers natural color accuracy and stunning detail. The Snapdragon 888 chipset paired with 8GB RAM ensures lightning-fast performance. Enjoy the fluid 6.55-inch AMOLED display with 120Hz refresh rate. Warp Charge 65T technology powers up your phone to a day's charge in just 29 minutes. With OxygenOS providing a clean Android experience, the OnePlus 9 is perfect for power users who demand speed and efficiency."
        },
      ],
      "iOS Phones": [
        {
          "name": "iPhone 13",
          "price": "999",
          "image": "https://images.unsplash.com/photo-1603898037225-6c5821b28b7e",
          "description": "The iPhone 13 redefines smartphone excellence with Apple's A15 Bionic chip, the fastest chip in any smartphone. The advanced dual-camera system with Cinematic mode brings Hollywood-style focus transitions to your videos. The 6.1-inch Super Retina XDR display is 28% brighter, perfect for outdoor viewing. Enjoy incredible all-day battery life that lasts up to 19 hours of video playback. With 5G capability, Ceramic Shield protection, and iOS ecosystem integration, the iPhone 13 delivers the premium Apple experience you expect."
        },
        {
          "name": "iPhone 12",
          "price": "899",
          "image": "https://images.unsplash.com/photo-1603898037225-6c5821b28b7e",
          "description": "Still a powerhouse in today's market, the iPhone 12 features the A14 Bionic chip delivering exceptional performance. The dual-camera system with Night mode captures stunning low-light photos. The beautiful 6.1-inch Super Retina XDR display offers edge-to-edge brilliance. Ceramic Shield provides 4x better drop performance. Experience superfast 5G connectivity and MagSafe wireless charging. With water resistance and the reliability of iOS updates for years to come, the iPhone 12 remains an excellent choice for those seeking proven Apple quality."
        },
      ],
      "Accessories": [
        {
          "name": "Phone Case",
          "price": "29",
          "image": "https://images.unsplash.com/photo-1603415526960-f1b5d0b7de41",
          "description": "Protect your valuable investment with this premium phone case combining style and durability. Made from high-quality TPU and polycarbonate materials, it provides military-grade drop protection while maintaining a slim profile. The raised bezels protect your screen and camera from scratches. Precise cutouts ensure easy access to all ports and buttons. The anti-slip texture provides secure grip, and the case is compatible with wireless charging. Available in multiple colors to match your style, this case offers complete protection without adding bulk."
        },
        {
          "name": "Screen Protector",
          "price": "19",
          "image": "https://images.unsplash.com/photo-1603415526960-f1b5d0b7de41",
          "description": "Guard your phone's display with this premium tempered glass screen protector. Made from Japanese glass with 9H hardness rating, it resists scratches from keys, coins, and everyday wear. The ultra-thin 0.33mm design maintains perfect touch sensitivity and clarity. Oleophobic coating repels fingerprints and smudges for a pristine display. Easy bubble-free installation takes seconds with the included alignment tool. The case-friendly design ensures compatibility with most phone cases. Protect your screen from cracks and scratches while preserving the original display quality."
        },
      ],
      "Refurbished Phones": [
        {
          "name": "Refurbished Galaxy S20",
          "price": "499",
          "image": "https://images.unsplash.com/photo-1580894894511-6c71a6b97b96",
          "description": "Get flagship performance at an incredible value with this professionally refurbished Galaxy S20. Each device undergoes rigorous 50-point inspection and testing to ensure like-new functionality. Featuring the powerful Snapdragon 865 processor, stunning 6.2-inch AMOLED display with 120Hz refresh rate, and versatile triple camera system with 64MP telephoto lens. Includes new battery with minimum 85% capacity, 30-day return policy, and 90-day warranty. Complete with original accessories in new packaging. Experience premium Samsung technology at a fraction of the original cost."
        },
        {
          "name": "Refurbished iPhone 11",
          "price": "599",
          "image": "https://images.unsplash.com/photo-1580894894511-6c71a6b97b96",
          "description": "Experience authentic Apple quality with this certified refurbished iPhone 11. Professionally restored to pristine condition through comprehensive testing and replacement of any defective parts. Features the powerful A13 Bionic chip, stunning dual-camera system with Night mode and 4K video, and the vibrant 6.1-inch Liquid Retina display. Comes with new battery guaranteed to hold 85%+ capacity, includes charging cable and adapter, backed by 90-day warranty. Get the iOS ecosystem experience with Face ID, wireless charging, and years of software updates ahead, all at substantial savings."
        },
      ],
    },
    "Watches": {
      "Men Watches": [
        {
          "name": "Men Classic Watch",
          "price": "199",
          "image": "https://images.unsplash.com/photo-1600185369335-4dc70283e3de",
          "description": "Elevate your style with this timeless men's classic watch that exudes sophistication. The stainless steel case with polished and brushed finishes creates visual depth. The minimalist dial features elegant Roman numerals and precision quartz movement for reliable timekeeping. Genuine leather strap with contrast stitching provides comfort and durability. Water-resistant up to 50 meters, scratch-resistant sapphire crystal protects the face. Perfect for business meetings, formal events, or everyday elegance. This versatile timepiece transitions seamlessly from boardroom to dinner, making it an essential addition to any gentleman's collection."
        },
        {
          "name": "Men Sport Watch",
          "price": "149",
          "image": "https://images.unsplash.com/photo-1600185369335-4dc70283e3de",
          "description": "Built for active lifestyles, this rugged sport watch combines functionality with bold style. The reinforced resin case withstands impacts while the mineral crystal face resists scratches. Digital display shows time, date, stopwatch, alarm, and countdown timer. Water-resistant to 100 meters, perfect for swimming and water sports. Electro-luminescent backlight provides visibility in dark conditions. The comfortable silicone strap stays secure during intense activities. Battery life extends up to 3 years. Whether hitting the gym, trail running, or weekend adventures, this reliable sport watch keeps pace with your active lifestyle."
        },
      ],
      "Women Watches": [
        {
          "name": "Women Elegant Watch",
          "price": "179",
          "image": "https://images.unsplash.com/photo-1611025158223-d6b18f084e16",
          "description": "Make a statement with this exquisitely designed women's watch that embodies refined elegance. The rose gold-plated stainless steel case catches light beautifully. The mother-of-pearl dial features delicate crystal hour markers that sparkle with movement. Precision Japanese quartz movement ensures accurate timekeeping. The slim mesh bracelet with adjustable clasp provides comfortable all-day wear. Water-resistant to 30 meters and scratch-resistant mineral crystal. This versatile piece complements both professional attire and evening wear, adding a touch of sophistication to any outfit. A perfect gift or personal indulgence."
        },
        {
          "name": "Women Sport Watch",
          "price": "159",
          "image": "https://images.unsplash.com/photo-1611025158223-d6b18f084e16",
          "description": "Designed for women who lead active lives without compromising style. This sport watch features a lightweight yet durable polymer case in modern colors. The clear digital display shows time, date, step counter, and calorie tracker. Water-resistant to 50 meters for swimming and aquatic activities. The soft silicone strap in complementary colors ensures comfort during workouts. Includes multiple alarm functions and stopwatch. Backlight illumination for low-light visibility. Long-lasting battery provides months of use. Whether yoga, running, or gym sessions, this stylish sport watch motivates you to reach your fitness goals."
        },
      ],
      "Analogue Watches": [
        {
          "name": "Analogue Classic",
          "price": "129",
          "image": "https://images.unsplash.com/photo-1523275335684-37898b6baf30",
          "description": "Experience timeless craftsmanship with this traditional analogue watch. The brushed stainless steel case houses reliable Japanese quartz movement. The clean white dial with black Arabic numerals ensures easy readability. Blue-tinted hands add subtle sophistication. The genuine leather strap with traditional buckle closure develops beautiful patina over time. Domed mineral crystal creates vintage appeal while resisting scratches. Water-resistant to 30 meters protects against splashes. This classic timepiece celebrates traditional watchmaking while providing modern reliability. An heirloom-quality watch that never goes out of style."
        },
        {
          "name": "Analogue Sport",
          "price": "139",
          "image": "https://images.unsplash.com/photo-1523275335684-37898b6baf30",
          "description": "Merge athletic functionality with analogue elegance in this sporty timepiece. The robust stainless steel case features a rotating bezel for timing activities. Luminous hands and markers provide visibility in any condition. Date window at 3 o'clock adds practical functionality. The durable nylon NATO strap withstands rigorous use and dries quickly. Water-resistant to 100 meters makes it suitable for swimming. Scratch-resistant mineral crystal protects the face. Precision quartz movement ensures accuracy. This versatile watch transitions from outdoor adventures to casual gatherings, offering style and substance for active individuals."
        },
      ],
      "Digital Watches": [
        {
          "name": "Digital Sport Watch",
          "price": "99",
          "image": "https://images.unsplash.com/photo-1524592094714-0f0654e20314",
          "description": "Embrace modern functionality with this feature-packed digital sport watch. The high-contrast LCD displays time, date, dual time zones, stopwatch, and countdown timer. Shock-resistant construction withstands tough conditions. Water-resistant to 200 meters for serious water activities. The rugged resin band and case ensure durability during extreme sports. LED backlight illuminates the display in darkness. Multiple alarms keep you on schedule. Five-year battery life means worry-free operation. Perfect for outdoor enthusiasts, athletes, and anyone needing reliable timekeeping in challenging environments. Built tough to match your adventurous spirit."
        },
        {
          "name": "Digital Casual Watch",
          "price": "89",
          "image": "https://images.unsplash.com/photo-1524592094714-0f0654e20314",
          "description": "Enjoy straightforward functionality with this sleek digital casual watch. The minimalist design features easy-to-read digital display showing time, date, and day. Simple three-button operation makes setting time effortless. The comfortable resin strap suits all-day wear. Water-resistant to 50 meters handles everyday exposure. Auto-calendar programmed through 2099 eliminates manual date adjustments. Hourly time signal optional. LED backlight for nighttime visibility. Lightweight construction won't weigh down your wrist. This reliable everyday watch delivers essential features without complexity, perfect for students, professionals, or anyone preferring straightforward timekeeping."
        },
      ],
      "Smart Watches": [
        {
          "name": "Apple Watch Series 7",
          "price": "399",
          "image": "https://images.unsplash.com/photo-1579586337278-3befd40fd17a",
          "description": "The Apple Watch Series 7 represents the pinnacle of wearable technology. The larger always-on Retina display with 20% more screen area provides effortless readability. Advanced health sensors track blood oxygen, ECG, heart rate, and sleep patterns. Fitness tracking for dozens of workout types with automatic detection. Crash detection and fall detection provide safety features. Swim-proof with 50m water resistance. Fast charging reaches 80% in 45 minutes. Seamless integration with iPhone for calls, messages, and notifications. Customize with thousands of watch faces and bands. This comprehensive health and connectivity device transforms how you interact with technology daily."
        },
        {
          "name": "Samsung Galaxy Watch 4",
          "price": "349",
          "image": "https://images.unsplash.com/photo-1579586337278-3befd40fd17a",
          "description": "Samsung's Galaxy Watch 4 combines sophisticated health monitoring with Android ecosystem integration. Body composition analysis provides insights into muscle, fat, and water percentages. Advanced sleep tracking with snore detection improves rest quality. Continuous heart rate monitoring and ECG functionality. GPS tracking for accurate workout mapping. The vibrant Super AMOLED display remains visible in sunlight. Rotating bezel provides intuitive navigation. Compatible with Android phones for seamless connectivity. Customize with downloadable watch faces and interchangeable bands. Long battery life sustains multiple days of use. This feature-rich smartwatch empowers you to take control of your health and connectivity."
        },
      ],
    },
    "Audio": {
      "Headphones": [
        {
          "name": "Sony WH-1000XM4",
          "price": "299",
          "image": "https://images.unsplash.com/photo-1505740420928-5e560c06d30e",
          "description": "Experience audio perfection with Sony's industry-leading noise-canceling headphones. The WH-1000XM4 features adaptive sound control that adjusts to your environment automatically. Exceptional noise cancellation blocks out ambient sound completely. LDAC codec support delivers hi-res audio wirelessly. Speak-to-chat automatically pauses music when you start talking. Touch controls on ear cups provide intuitive operation. Premium comfort with soft padding enables all-day wear. 30-hour battery life with quick-charge providing 5 hours from 10 minutes. Multipoint connection switches seamlessly between devices. These headphones define premium audio with uncompromising quality."
        },
        {
          "name": "Bose QC35 II",
          "price": "279",
          "image": "https://images.unsplash.com/photo-1505740420928-5e560c06d30e",
          "description": "Bose QuietComfort 35 II delivers legendary noise cancellation and balanced sound. Three levels of noise canceling adapt to your environment. Built-in Google Assistant and Alexa provide voice control convenience. Exceptional comfort from protein leather cushions enables extended listening. Balanced audio signature suits all music genres. Dual-microphone system ensures crystal-clear calls even in noisy environments. 20-hour wireless battery life keeps music playing all day. Folds flat into compact carrying case for travel. Lightweight construction eliminates fatigue. These iconic headphones blend proven technology with reliable performance for discerning listeners."
        },
      ],
      "Speakers": [
        {
          "name": "JBL Flip 5",
          "price": "99",
          "image": "https://images.unsplash.com/photo-1608043152269-423dbba4e7e1",
          "description": "Take powerful sound anywhere with the waterproof JBL Flip 5 portable speaker. Despite compact size, it delivers surprisingly loud and clear audio with deep bass. IPX7 waterproof rating means complete submersion protection for pool parties and beach days. 12-hour battery life keeps the party going all day. PartyBoost feature connects multiple JBL speakers for massive sound. Durable fabric material and rugged design withstand drops and bumps. Available in vibrant colors to match your style. Wireless Bluetooth streaming from any device. This go-anywhere speaker proves great sound doesn't require large size."
        },
        {
          "name": "Sony SRS-XB12",
          "price": "59",
          "image": "https://images.unsplash.com/photo-1608043152269-423dbba4e7e1",
          "description": "Sony's ultra-portable SRS-XB12 delivers impressive sound in pocket-sized form. EXTRA BASS technology enhances low frequencies for rich sound. IP67 rating provides complete dust and waterproof protection. Detachable strap easily clips to backpack or bike. 16-hour battery life outlasts your longest adventures. Speakerphone functionality handles calls clearly. Connects wirelessly via Bluetooth to smartphones and tablets. Lightweight design weighs less than a can of soda. Available in fun colors perfect for expressing personality. This tiny powerhouse proves you don't need to sacrifice sound quality for ultimate portability."
        },
      ],
      "Earbuds": [
        {
          "name": "AirPods Pro",
          "price": "249",
          "image": "https://images.unsplash.com/photo-1590658268037-6bf12165a8df",
          "description": "Apple's AirPods Pro redefine wireless earbuds with active noise cancellation and spatial audio. Adaptive EQ automatically tunes music to your ear shape. Transparency mode lets you hear surroundings when needed. Three sizes of silicone tips ensure secure, comfortable fit. Sweat and water-resistant design handles intense workouts. Computational audio and H1 chip deliver crystal-clear calls. Spatial audio with dynamic head tracking creates immersive soundstage. 4.5 hours per charge, 24 hours with MagSafe case. Seamless integration with Apple devices through instant pairing. These premium earbuds deliver the complete iOS audio experience."
        },
        {
          "name": "Galaxy Buds Pro",
          "price": "199",
          "image": "https://images.unsplash.com/photo-1590658268037-6bf12165a8df",
          "description": "Samsung Galaxy Buds Pro bring flagship audio features to true wireless earbuds. Intelligent active noise cancellation adapts to your environment automatically. 360 Audio creates immersive spatial sound experience. Two-way speakers deliver rich, balanced audio across frequencies. IPX7 water resistance handles sweat and rain without worry. Voice Detect automatically switches to Ambient mode when you speak. 8-hour battery life extends to 28 hours with charging case. Seamless switching between Samsung devices. Comfortable ergonomic design for all-day wear. These feature-packed earbuds provide premium audio for Android users demanding the best."
        },
      ],
      "Home Audio": [
        {
          "name": "Bose Home Speaker 500",
          "price": "399",
          "image": "https://images.unsplash.com/photo-1545454675-3531b543be5d",
          "description": "Transform your living space with Bose Home Speaker 500's room-filling sound. Proprietary drivers arranged for wide soundstage create spacious audio. Built-in Alexa and Google Assistant provide voice control convenience. Eight-microphone array picks up commands even during loud music. Elegant aluminum body with premium finishes complements modern decor. LCD screen displays album art and station information. Bluetooth, Wi-Fi, and AirPlay 2 connectivity offer multiple streaming options. Create multi-room audio system with additional Bose speakers. One-touch presets provide instant access to favorite stations. This sophisticated speaker delivers audiophile sound with smart home integration."
        },
        {
          "name": "Sonos One SL",
          "price": "299",
          "image": "https://images.unsplash.com/photo-1545454675-3531b543be5d",
          "description": "Sonos One SL delivers legendary Sonos sound without voice control. Two Class-D digital amplifiers perfectly tuned to drivers deliver rich, detailed audio. Trueplay technology adapts sound to room acoustics using iPhone or iPad. Stream from 100+ services including Spotify, Apple Music, and more. Pair two speakers for stereo separation or use throughout home for multi-room audio. Humidity-resistant design suits bathrooms and outdoor covered areas. Sleek minimalist design in black or white fits any decor. Touch controls on top surface provide intuitive operation. Apple AirPlay 2 compatible. This versatile speaker prioritizes pure audio quality for music lovers."
        },
      ],
    },
    "TVs": {
      "LED TVs": [
        {
          "name": "Samsung LED 55\"",
          "price": "699",
          "image": "https://images.unsplash.com/photo-1593359677879-a4bb92f829d1",
          "description": "Samsung's 55-inch LED TV delivers stunning picture quality with Crystal Display technology. 4K UHD resolution presents 4x more pixels than Full HD for incredible detail. PurColor technology expresses wide spectrum of colors for lifelike images. HDR support reveals subtle details in bright and dark scenes. Motion Xcelerator ensures smooth fast-action sequences without blur. Smart TV platform provides access to Netflix, Prime Video, Disney+, and more. Multiple HDMI and USB ports connect gaming consoles and devices. Slim bezel-less design maximizes screen space. Game Enhancer automatically optimizes settings for gaming. This versatile LED TV offers premium features at exceptional value."
        },
        {
          "name": "LG LED 50\"",
          "price": "799",
          "image": "https://images.unsplash.com/photo-1593359677879-a4bb92f829d1",
          "description": "LG's 50-inch LED TV combines smart features with reliable picture quality. 4K Ultra HD resolution displays sharp, detailed images. Active HDR adjusts brightness and contrast scene-by-scene. AI ThinQ technology enables voice control through Google Assistant and Alexa. webOS smart platform provides intuitive navigation and app access. Quad Core Processor enhances processing for smoother operation. Wide viewing angles maintain color accuracy from any seat. Multiple ports accommodate gaming consoles, sound bars, and streaming devices. Sports Alert notifies you when favorite teams play. This feature-rich LED TV delivers entertainment value for the whole family."
        },
      ],
      "OLED TVs": [
        {
          "name": "LG OLED 55\"",
          "price": "1299",
          "image": "https://images.unsplash.com/photo-1593359677879-a4bb92f829d1",
          "description": "Experience self-lit pixel perfection with LG's 55-inch OLED TV. Each of 8.3 million pixels illuminates independently for perfect blacks and infinite contrast. Dolby Vision IQ and Dolby Atmos create cinematic home theater experience. α9 Gen 4 AI Processor 4K enhances every frame using deep learning algorithms. 120Hz refresh rate and HDMI 2.1 deliver ultimate gaming performance. Filmmaker Mode preserves director's creative intent. Ultra-thin design seemingly disappears into the wall. webOS 6.0 provides seamless streaming from all major services. Game Optimizer consolidates game settings. This premium OLED represents the pinnacle of television technology."
        },
        {
          "name": "Sony OLED 65\"",
          "price": "1499",
          "image": "https://images.unsplash.com/photo-1593359677879-a4bb92f829d1",
          "description": "Sony's 65-inch OLED TV brings cinematic quality home with breathtaking picture. Cognitive Processor XR understands how humans see and hear, delivering natural viewing experience. XR OLED Contrast Pro enhances brightness while maintaining perfect blacks. Acoustic Surface Audio+ turns screen into speaker for sound-from-picture effect. Perfect for PS5 with HDMI 2.1, 4K 120fps, and VRR support. Google TV organizes content from all streaming services intelligently. BRAVIA CORE provides premium Sony Pictures entertainment. Ambient Optimization adjusts picture and sound to room environment. Premium aluminum frame and minimalist stand exude elegance. This flagship OLED delivers reference-quality entertainment."
        },
      ],
      "QLED TVs": [
        {
          "name": "Samsung QLED 55\"",
          "price": "1199",
          "image": "https://images.unsplash.com/photo-1593359677879-a4bb92f829d1",
          "description": "Samsung's 55-inch QLED TV showcases Quantum Dot technology for a billion brilliant colors. 100% Color Volume maintains vivid colors at any brightness level. Quantum HDR provides expansive contrast with remarkable detail. Anti-Reflection screen reduces glare for comfortable viewing in bright rooms. Object Tracking Sound follows action across the screen. Quantum Processor 4K upscales content to near-4K quality. Built-in Alexa, Bixby, and Google Assistant respond to voice commands. Game Mode Pro optimizes settings automatically for console gaming. Ambient Mode displays art or useful information when not watching. This innovative QLED delivers premium visual experience."
        },
        {
          "name": "Samsung QLED 65\"",
          "price": "1499",
          "image": "https://images.unsplash.com/photo-1593359677879-a4bb92f829d1",
          "description": "Go bigger with Samsung's 65-inch QLED delivering immersive viewing experience. Quantum Dot technology produces over a billion shades with incredible accuracy. Quantum HDR 16X reveals exceptional detail in highlights and shadows. Direct Full Array precisely controls backlighting zones. Ultra Viewing Angle ensures consistent color from any seat. Adaptive Picture adjusts automatically to room lighting conditions. Real Game Enhancer+ reduces input lag for competitive advantage. Tap View mirrors phone content with simple tap on TV. One Connect Box simplifies cable management. Ultra Slim design mounts flush to wall. This large-format QLED transforms your entertainment space into home theater."
        },
      ],
      "Smart TVs": [
        {
          "name": "LG Smart 55\"",
          "price": "1099",
          "image": "https://images.unsplash.com/photo-1593359677879-a4bb92f829d1",
          "description": "LG's 55-inch Smart TV platform webOS delivers intuitive streaming experience. NanoCell technology purifies colors removing dull tones for richer images. Full Array Dimming enhances contrast by precisely controlling backlight zones. AI Picture and AI Sound optimize quality automatically. ThinQ AI responds to voice commands through Magic Remote. Access Netflix, Amazon Prime, Disney+, and more with one click. FILMMAKER MODE displays content as director intended. Cloud Gaming services play without console. Home Dashboard controls compatible smart home devices. Multiple screen configurations display content simultaneously. This intelligent Smart TV simplifies and enhances your entertainment experience."
        },
        {
          "name": "Sony Smart 65\"",
          "price": "1299",
          "image": "https://images.unsplash.com/photo-1593359677879-a4bb92f829d1",
          "description": "Sony's 65-inch Smart TV combines premium picture with intelligent Google TV platform. TRILUMINOS PRO reproduces more colors than conventional TVs for natural images. X-Balanced Speaker delivers clear dialogue and dynamic range. Cognitive Processor XR cross-analyzes data optimizing every element simultaneously. Works seamlessly with PS5 for next-gen gaming features. Google TV organizes content from apps and subscriptions in one place. Voice search finds movies, shows, and answers questions instantly. Chromecast built-in streams from phone, tablet, or laptop. Apple AirPlay shares content from iOS devices. This feature-rich Smart TV delivers comprehensive entertainment hub."
        },
      ],
    },
    "Furniture": {
      "Sofas": [
        {
          "name": "Leather Sofa 3-Seater",
          "price": "499",
          "image": "https://images.unsplash.com/photo-1555041469-a586c61ea9bc",
          "description": "Indulge in luxury with this premium leather sofa crafted for comfort and longevity. Top-grain leather develops beautiful patina over time while remaining soft and supple. Solid hardwood frame ensures structural integrity for years. High-density foam cushions maintain shape while providing plush seating. Three spacious seats accommodate family and guests comfortably. Classic design with clean lines complements traditional and contemporary decor. Reinforced corner blocks prevent wobbling. Easy-to-clean surface resists spills and stains. Arrives with sturdy legs requiring minimal assembly. This timeless leather sofa serves as the centerpiece of your living room, combining elegance with durability."
        },
        {
          "name": "Fabric Sofa Modern",
          "price": "399",
          "image": "https://images.unsplash.com/photo-1555041469-a586c61ea9bc",
          "description": "Embrace contemporary style with this modern fabric sofa in trendy colors. Breathable polyester blend fabric provides comfort while resisting wear and fading. Sleek low profile and tapered wooden legs create minimalist aesthetic. Plush cushioning with removable covers allows easy cleaning. Sturdy wood frame supports years of daily use. Compact footprint fits apartments and smaller spaces without sacrificing seating capacity. Neutral color options coordinate with various decor styles. Simple assembly with provided tools and instructions. This stylish fabric sofa delivers comfort and modern design at accessible price point, perfect for first apartments or living room refresh."
        },
      ],
      "Chairs": [
        {
          "name": "Ergonomic Office Chair",
          "price": "149",
          "image": "https://images.unsplash.com/photo-1580480055273-228ff5388ef8",
          "description": "Revolutionize your workspace with this ergonomic office chair designed for all-day comfort. Breathable mesh back promotes airflow preventing heat buildup during long sessions. Adjustable lumbar support relieves lower back strain. Multi-functional controls customize height, tilt tension, and armrest positions. Thick padded seat cushion maintains comfort through extended sitting. Smooth-rolling casters glide across carpet or hard floors. 360-degree swivel enables easy multitasking. Weight capacity supports up to 300 lbs. BIFMA certified for safety and durability. Easy assembly with included tools. This professional chair transforms your home office into productivity haven while protecting your health."
        },
        {
          "name": "Gaming Chair RGB",
          "price": "199",
          "image": "https://images.unsplash.com/photo-1580480055273-228ff5388ef8",
          "description": "Dominate your gaming sessions with this high-performance RGB gaming chair. Customizable RGB lighting with multiple color modes creates immersive gaming atmosphere. Racing-style bucket seat with side bolsters provides supportive embrace. Premium PU leather resists spills and cleans easily. Adjustable armrests, seat height, and recline up to 180 degrees for power naps. Included lumbar and neck pillows support proper posture during marathon sessions. Heavy-duty metal base supports up to 330 lbs. Class 4 gas lift ensures smooth height adjustment. Built-in cable management keeps setup tidy. This feature-loaded gaming chair elevates both performance and streaming setup aesthetics."
        },
      ],
      "Tables": [
        {
          "name": "Dining Table 6-Seater",
          "price": "299",
          "image": "https://images.unsplash.com/photo-1617806118233-18e1de247200",
          "description": "Gather family and friends around this beautiful 6-seater dining table. Solid wood construction ensures stability and longevity for generations. Rich finish showcases natural wood grain patterns. Spacious rectangular top accommodates six chairs comfortably with room for centerpieces. Sturdy turned legs provide classic elegance and support. Smooth surface resists scratches and wipes clean easily. Perfect dimensions fit standard dining rooms without overwhelming space. Some assembly required with detailed instructions. Water-resistant coating protects against spills and heat marks. This versatile dining table creates welcoming space for meals, homework, game nights, and cherished family memories."
        },
        {
          "name": "Coffee Table Modern",
          "price": "199",
          "image": "https://images.unsplash.com/photo-1617806118233-18e1de247200",
          "description": "Anchor your living room with this sleek modern coffee table combining form and function. Tempered glass top provides contemporary look while allowing visual space flow. Sturdy metal frame in matte finish ensures stability and modern industrial aesthetic. Lower shelf offers additional storage for books, remotes, or decorative items. Rounded edges prevent bumps and injuries. Easy-to-clean surfaces maintain pristine appearance. Compact size suits apartments while providing ample surface area. Protective pads prevent floor scratching. Quick assembly with minimal tools required. This stylish coffee table serves as functional centerpiece tying together your living room design while providing practical everyday utility."
        },
      ],
      "Beds": [
        {
          "name": "Queen Bed Frame",
          "price": "399",
          "image": "https://images.unsplash.com/photo-1505693416388-ac5ce068fe85",
          "description": "Experience restful sleep on this elegantly designed queen bed frame. Solid wood construction provides robust support for mattress and sleepers. Attractive headboard adds visual interest and comfort for reading in bed. Slatted base eliminates need for box spring saving money and space. Center support leg prevents sagging over time. Classic design complements traditional and contemporary bedrooms. Smooth finish resists scratches and cleans easily. Accommodates standard queen mattress perfectly. Moderate assembly required with clear instructions. Under-bed clearance allows storage bins or cleaning access. This timeless bed frame transforms bedroom into peaceful retreat combining style, support, and value."
        },
        {
          "name": "King Bed with Storage",
          "price": "499",
          "image": "https://images.unsplash.com/photo-1505693416388-ac5ce068fe85",
          "description": "Maximize bedroom space with this king-size bed featuring integrated storage solutions. Spacious drawers on both sides provide organized storage for linens, clothes, or seasonal items. Smooth-gliding drawer mechanisms with safety stops operate quietly. Solid wood frame with reinforced slats supports heavy mattresses without box spring. Tall upholstered headboard offers comfortable backrest for reading or watching TV. Neutral fabric coordinates with any decor style. Under-drawer clearance maintains carpet or floor protection. Assembly required with two people recommended. Storage capacity eliminates need for separate dressers in smaller rooms. This multifunctional bed combines sleeping comfort with practical storage maximizing bedroom efficiency."
        },
      ],
      "Storage Units": [
        {
          "name": "Wardrobe 3-Door",
          "price": "299",
          "image": "https://images.unsplash.com/photo-1595428774223-ef52624120d2",
          "description": "Organize your clothing collection with this spacious 3-door wardrobe. Three separate compartments offer versatile storage options for hanging clothes and folded items. Hanging rod supports substantial weight for coats, suits, and dresses. Interior shelves accommodate folded clothes, shoes, or accessories. Magnetic door catches keep doors securely closed. Sturdy engineered wood construction ensures stability and longevity. Neutral finish complements various bedroom styles. Anti-tip hardware provides safety for families. Some assembly required with detailed instructions. Adjustable feet level wardrobe on uneven floors. This practical storage solution brings order to bedrooms lacking adequate closet space."
        },
        {
          "name": "Bookshelf 5-Tier",
          "price": "199",
          "image": "https://images.unsplash.com/photo-1595428774223-ef52624120d2",
          "description": "Display your literary collection with this attractive 5-tier bookshelf. Five spacious shelves accommodate books, decorative items, plants, or photos. Open design allows easy access and creates airy feel. Sturdy construction supports substantial weight on each shelf. Neutral finish works with traditional or modern decor. Vertical design maximizes storage while minimizing floor space. Anti-tip kit included for wall anchoring ensuring safety. Adjustable shelves customize spacing for tall books or decorative objects. Easy assembly with provided hardware and instructions. This versatile bookshelf organizes and displays your treasures while adding character to living rooms, bedrooms, or home offices."
        },
      ],
    },
    "Laptops": {
      "Gaming Laptops": [
        {
          "name": "ASUS ROG Strix G15",
          "price": "1499",
          "image": "https://images.unsplash.com/photo-1603302576837-37561b2e2302",
          "description": "Unleash gaming performance with ASUS ROG Strix G15 powered by AMD Ryzen 9 processor. NVIDIA GeForce RTX 3070 graphics delivers stunning visuals with ray tracing technology. 15.6-inch FHD display with 300Hz refresh rate ensures buttery-smooth gameplay. 16GB DDR4 RAM handles multitasking while streaming and gaming simultaneously. 1TB NVMe SSD provides lightning-fast load times. Advanced cooling system with liquid metal thermal compound maintains optimal temperatures. RGB keyboard with per-key lighting customizes your setup. WiFi 6 ensures lag-free online gaming. Dolby Atmos audio creates immersive soundscape. This powerhouse laptop dominates AAA titles and competitive esports with uncompromising performance."
        },
        {
          "name": "MSI GE76 Raider",
          "price": "1799",
          "image": "https://images.unsplash.com/photo-1603302576837-37561b2e2302",
          "description": "Command the battlefield with MSI GE76 Raider featuring Intel Core i7 processor. NVIDIA GeForce RTX 3080 graphics pushes frame rates to extreme levels. 17.3-inch FHD display with 360Hz refresh rate eliminates motion blur completely. 32GB DDR4 RAM future-proofs for demanding games and content creation. 2TB NVMe SSD stores massive game library. Mystic Light RGB bar and per-key keyboard lighting creates stunning visual effects. Cooler Boost Trinity+ keeps system running cool under heavy loads. Nahimic 3 audio with Hi-Res certification delivers exceptional sound. Killer WiFi 6E prioritizes gaming traffic. This premium gaming laptop represents the ultimate mobile gaming experience."
        },
      ],
      "Business Laptops": [
        {
          "name": "Dell Latitude 7420",
          "price": "1299",
          "image": "https://images.unsplash.com/photo-1496181133206-80ce9b88a853",
          "description": "Conduct business confidently with Dell Latitude 7420 built for professionals. Intel 11th Gen Core i7 processor handles complex workloads efficiently. 14-inch FHD display with anti-glare coating enables outdoor visibility. 16GB RAM multitasks between applications seamlessly. 512GB SSD provides secure, fast storage for sensitive documents. Military-grade durability survives drops, vibrations, and extreme temperatures. Intelligent privacy features include webcam shutter and proximity sensor. Long battery life powers full workday without charging. Thunderbolt 4 ports connect to multiple displays and peripherals. Windows 10 Pro includes advanced security and management features. This enterprise-grade laptop ensures productivity anywhere business takes you."
        },
        {
          "name": "HP EliteBook 840",
          "price": "1199",
          "image": "https://images.unsplash.com/photo-1496181133206-80ce9b88a853",
          "description": "Elevate your professional image with HP EliteBook 840 combining elegance and power. Intel Core i5 processor delivers responsive performance for business applications. 14-inch FHD touchscreen with narrow bezels maximizes screen real estate. 16GB RAM ensures smooth multitasking during video calls and presentations. 256GB SSD boots in seconds and protects data with hardware encryption. Premium aluminum chassis exudes sophistication in meetings. HP Sure View privacy screen prevents visual hacking in public spaces. Backlit keyboard enables comfortable typing in dim environments. Bang & Olufsen audio provides clear conference calls. Extensive connectivity includes USB-C, HDMI, and traditional ports. This versatile business laptop impresses clients while handling demanding professional workloads."
        },
      ],
      "Ultrabooks": [
        {
          "name": "Dell XPS 13",
          "price": "999",
          "image": "https://images.unsplash.com/photo-1588872657578-7efd1f1555ed",
          "description": "Experience portable perfection with Dell XPS 13, the gold standard in ultrabooks. 13.4-inch InfinityEdge display maximizes screen in compact chassis. Intel 11th Gen Core i5 processor balances performance and battery efficiency. 8GB LPDDR4x RAM handles everyday computing smoothly. 256GB SSD provides fast, reliable storage. Premium machined aluminum and carbon fiber construction feels incredibly solid. Weighing just 2.64 lbs, it slips into any bag effortlessly. Exceptional battery life powers through full workdays. Killer WiFi 6 maintains strong connectivity. Precision touchpad provides laptop-best navigation. This award-winning ultrabook perfectly balances portability, performance, and premium build quality for mobile professionals."
        },
        {
          "name": "MacBook Air M2",
          "price": "1199",
          "image": "https://images.unsplash.com/photo-1588872657578-7efd1f1555ed",
          "description": "Discover breakthrough performance with MacBook Air powered by Apple M2 chip. Revolutionary architecture delivers up to 18 hours of battery life. 13.6-inch Liquid Retina display with 500 nits brightness showcases stunning visuals. 8GB unified memory enables efficient multitasking. 256GB SSD provides blazing-fast storage. Fanless design operates silently regardless of workload. 1080p FaceTime HD camera ensures professional video call quality. Three-microphone array with directional beamforming captures voice clearly. MagSafe charging frees up Thunderbolt ports for accessories. macOS Ventura integrates seamlessly with iPhone and iPad. This incredibly thin and light ultrabook redefines what's possible in portable computing power and efficiency."
        },
      ],
      "2-in-1 Laptops": [
        {
          "name": "HP Spectre x360",
          "price": "1399",
          "image": "https://images.unsplash.com/photo-1525547719571-a2d4ac8945e2",
          "description": "Adapt to any scenario with HP Spectre x360's versatile 2-in-1 design. 360-degree hinge transforms between laptop, tablet, tent, and stand modes. 13.5-inch 3:2 touchscreen provides more vertical space for productivity. Intel Core i7 processor powers through demanding applications. 16GB RAM handles multitasking effortlessly. 512GB SSD stores projects securely. Gem-cut design with precision craftsmanship turns heads. HP Rechargeable Stylus included for natural writing and drawing. Bang & Olufsen quad speakers deliver immersive audio. Privacy camera kill switch protects when not in use. Thunderbolt 4 enables fast data transfer and charging. This convertible laptop adapts to your workflow seamlessly."
        },
        {
          "name": "Lenovo Yoga 9i",
          "price": "1299",
          "image": "https://images.unsplash.com/photo-1525547719571-a2d4ac8945e2",
          "description": "Experience premium flexibility with Lenovo Yoga 9i's intelligent 2-in-1 design. 14-inch 4K touchscreen with Dolby Vision delivers stunning visual clarity. Intel Core i7 processor with Intel Iris Xe graphics accelerates creative work. 16GB RAM multitasks between creative applications smoothly. 1TB SSD provides ample space for projects and media. Rotating soundbar with Dolby Atmos creates immersive audio in any mode. Included active pen with garage storage charges automatically. Precision touchpad with haptic feedback enhances navigation. Intelligent cooling adapts to workload automatically. Rapid Charge restores 80% battery in one hour. This premium convertible combines power, versatility, and innovative features for creative professionals and demanding users."
        },
      ],
    },
    "Gaming": {
      "Consoles": [
        {
          "name": "PlayStation 5",
          "price": "499",
          "image": "https://images.unsplash.com/photo-1606144042614-b2417e99c4e3",
          "description": "Enter the next generation with PlayStation 5's groundbreaking gaming experience. Custom AMD Zen 2 CPU and RDNA 2 GPU deliver stunning 4K graphics at 120fps. Ultra-high-speed SSD eliminates loading screens virtually. Ray tracing creates realistic lighting and reflections. Tempest 3D AudioTech surrounds you with immersive soundscapes. DualSense controller features haptic feedback and adaptive triggers for tactile immersion. Backward compatibility plays thousands of PS4 games. 4K Blu-ray player streams movies in highest quality. PlayStation Plus Collection includes acclaimed titles. Exclusive games like Spider-Man, God of War, and Horizon define the platform. This revolutionary console redefines interactive entertainment."
        },
        {
          "name": "Xbox Series X",
          "price": "499",
          "image": "https://images.unsplash.com/photo-1606144042614-b2417e99c4e3",
          "description": "Power your gaming with Xbox Series X, the most powerful console ever. Custom AMD Zen 2 processor delivers 12 teraflops of processing power. True 4K gaming at 60fps with support up to 120fps. Quick Resume instantly switches between multiple games. 1TB custom NVMe SSD loads games in seconds. Smart Delivery ensures you play optimized version. Thousands of games across four generations through backward compatibility. Xbox Game Pass provides unlimited access to hundreds of games. Ray tracing, spatial audio, and variable refresh rate enhance immersion. Play anywhere across console, PC, and mobile with cloud gaming. This powerhouse console future-proofs your gaming investment."
        },
      ],
      "Games": [
        {
          "name": "The Last of Us Part II",
          "price": "59",
          "image": "https://images.unsplash.com/photo-1550745165-9bc0b252726f",
          "description": "Embark on Ellie's emotionally gripping journey in this narrative masterpiece. Naughty Dog's stunning visuals push PlayStation 4 to absolute limits. Brutal, visceral combat requires strategic thinking and resource management. Expansive environments reward exploration with hidden stories and supplies. Deep character development creates genuine emotional investment. Enhanced for PS5 with 60fps performance mode and faster loading. Extensive accessibility options ensure everyone can experience the story. Multiple difficulty levels accommodate all skill levels. New Game Plus mode adds replayability. This critically acclaimed adventure delivers unforgettable storytelling combined with refined gameplay mechanics that define modern gaming excellence."
        },
        {
          "name": "God of War Ragnarök",
          "price": "69",
          "image": "https://images.unsplash.com/photo-1550745165-9bc0b252726f",
          "description": "Continue Kratos and Atreus's epic Norse mythology adventure. Breathtaking visuals bring nine realms to life with stunning detail. Refined combat system introduces new weapons and abilities. Compelling father-son story explores complex family dynamics. Massive world filled with main quests, side missions, and hidden secrets. Boss battles provide spectacular cinematic moments. Accessibility features include customizable difficulty and assists. Photo mode captures incredible moments. Seamless camera never cuts maintaining immersion. Enhanced for PS5 with haptic feedback and adaptive triggers. This ambitious sequel expands upon its predecessor delivering one of PlayStation's finest exclusive experiences."
        },
      ],
      "Gaming Accessories": [
        {
          "name": "Razer BlackWidow V3",
          "price": "139",
          "image": "https://images.unsplash.com/photo-1587829741301-dc798b83add3",
          "description": "Elevate your gaming with Razer BlackWidow V3 mechanical keyboard. Razer Green switches provide tactile and clicky feedback perfect for gaming and typing. Transparent switch housing showcases Razer Chroma RGB lighting with 16.8 million colors. Durable construction rated for 80 million keystrokes ensures longevity. Aluminum top case provides premium feel and stability. Programmable macro support through Razer Synapse software. Multi-function digital dial and media keys control audio and lighting. Plush leatherette wrist rest provides ergonomic support during long sessions. USB passthrough port conveniently connects mouse or headset. This iconic gaming keyboard combines performance, durability, and customization for competitive edge."
        },
        {
          "name": "Logitech G Pro Wireless",
          "price": "129",
          "image": "https://images.unsplash.com/photo-1587829741301-dc798b83add3",
          "description": "Compete at the highest level with Logitech G Pro Wireless gaming mouse. HERO 25K sensor provides 1:1 tracking with zero smoothing or filtering. Wireless LIGHTSPEED technology delivers 1ms report rate matching wired performance. Weighing only 80 grams, it enables lightning-fast movements without fatigue. Ambidextrous design with removable side buttons suits all grip styles. POWERPLAY wireless charging compatibility eliminates battery anxiety. Mechanical button tensioning system provides crisp, consistent clicks. 60-hour battery life from single charge. Onboard memory stores profiles for tournament use. This esports-grade mouse chosen by professional gamers worldwide delivers uncompromising wireless performance."
        },
      ],
      "VR Gear": [
        {
          "name": "Meta Quest 3",
          "price": "499",
          "image": "https://images.unsplash.com/photo-1622979135225-d2ba269cf1ac",
          "description": "Step into mixed reality with Meta Quest 3's revolutionary all-in-one headset. Next-gen Snapdragon XR2 Gen 2 processor delivers twice the graphics performance. 4K+ Infinite Display provides stunning clarity with 1218 PPI per eye. Full-color passthrough enables seamless mixed reality experiences. Pancake lenses reduce headset size by 40% while improving optics. Touch Plus controllers offer precise tracking without external sensors. Access massive library of VR games and experiences. Wireless freedom eliminates cable hassles. Built-in spatial audio creates immersive soundscapes. Guardian safety system prevents collisions. This standalone VR headset brings science fiction to reality with cutting-edge mixed reality capabilities."
        },
        {
          "name": "PlayStation VR2",
          "price": "549",
          "image": "https://images.unsplash.com/photo-1622979135225-d2ba269cf1ac",
          "description": "Immerse yourself in next-gen VR with PlayStation VR2 designed exclusively for PS5. 4K HDR OLED display delivers 2000x2040 pixels per eye with 90/120Hz refresh rates. 110-degree field of view creates expansive virtual worlds. Eye tracking enables foveated rendering and intuitive interactions. Headset feedback adds tactile dimension to VR experiences. VR2 Sense controllers feature haptic feedback and adaptive triggers. Inside-out tracking eliminates external camera requirements. Single USB-C cable simplifies setup. 3D audio technology surrounds you with spatial sound. Growing library of exclusive VR titles harnesses PS5 power. This premium VR system defines the future of immersive PlayStation gaming."
        },
      ],
    },
    "Beauty": {
      "Skincare": [
        {
          "name": "CeraVe Moisturizing Cream",
          "price": "19",
          "image": "https://images.unsplash.com/photo-1556228578-0d85b1a4d571",
          "description": "Restore your skin's protective barrier with CeraVe Moisturizing Cream loved by dermatologists. Patented MVE technology releases essential ceramides and hyaluronic acid continuously throughout the day. Three essential ceramides restore and maintain skin's natural barrier. Hyaluronic acid retains skin's natural moisture. Fragrance-free, non-comedogenic formula won't clog pores. Rich, non-greasy texture absorbs quickly providing long-lasting hydration. Suitable for dry to very dry skin on face and body. Developed with dermatologists and accepted by National Eczema Association. Gentle enough for sensitive skin and daily use. This affordable moisturizer delivers professional-level hydration without prescription price, transforming dry skin into healthy, supple complexion."
        },
        {
          "name": "The Ordinary Niacinamide",
          "price": "12",
          "image": "https://images.unsplash.com/photo-1556228578-0d85b1a4d571",
          "description": "Target visible pores and uneven tone with The Ordinary Niacinamide 10% + Zinc 1% serum. High concentration of niacinamide (vitamin B3) reduces appearance of enlarged pores and regulates sebum production. Zinc PCA balances oil and reduces blemishes. Water-based formula absorbs quickly without pilling under makeup. Vegan, cruelty-free formulation free from parabens and sulfates. Apply twice daily after cleansing before heavier creams. Suitable for all skin types especially oily and congested skin. Clinical studies show visible improvements in skin texture within four weeks. This cult-favorite affordable serum delivers pharmaceutical-grade ingredients at accessible price point."
        },
      ],
      "Makeup": [
        {
          "name": "Fenty Beauty Foundation",
          "price": "39",
          "image": "https://images.unsplash.com/photo-1512496015851-a90fb38ba796",
          "description": "Discover your perfect match in Fenty Beauty Pro Filt'r foundation's inclusive 50-shade range. Lightweight, buildable coverage evens skin tone while feeling virtually weightless. Climate-adaptive technology resists sweat and humidity maintaining fresh appearance. Soft-matte finish photographs beautifully without flashback. Long-wearing formula lasts up to 12 hours without fading or oxidizing. Oil-free formulation won't clog pores making it suitable for sensitive skin. Available in variety of undertones ensuring true match for every complexion. Apply with brush, sponge, or fingers for customizable coverage. This revolutionary foundation celebrates diversity while delivering professional-quality performance redefining beauty industry standards for inclusivity and excellence."
        },
        {
          "name": "MAC Ruby Woo Lipstick",
          "price": "22",
          "image": "https://images.unsplash.com/photo-1512496015851-a90fb38ba796",
          "description": "Make statement with MAC's iconic Ruby Woo, the legendary blue-toned red lipstick. Matte finish delivers intense color payoff that lasts for hours. Classic shade flatters all skin tones creating universally stunning look. Retro-matte formula provides rich pigmentation without feeling dry. Smooth application glides on evenly without pulling or tugging. Long-wearing color resists transfer and fading through eating and drinking. Signature vanilla scent provides luxurious application experience. Refillable packaging reduces environmental impact. This cult-favorite shade has adorned countless celebrities and makeup artists worldwide. More than lipstick, Ruby Woo represents timeless beauty classic that never goes out of style."
        },
      ],
      "Haircare": [
        {
          "name": "Olaplex No.3 Treatment",
          "price": "28",
          "image": "https://images.unsplash.com/photo-1526947425960-945c6e72858f",
          "description": "Repair damaged hair bonds with Olaplex No.3 Hair Perfector at-home treatment. Patented bond-building technology works at molecular level repairing broken disulfide bonds. Reduces breakage and visibly strengthens hair after just one use. Works on all hair types including colored, chemically treated, and heat-damaged hair. Apply to damp hair, leave for minimum 10 minutes (longer for intensive repair), then shampoo and condition. Use once weekly or more for severely damaged hair. Vegan, cruelty-free formula free from sulfates, parabens, and phthalates. Professional salon technology now available for home use. This cult-favorite treatment transforms brittle, damaged hair into strong, healthy, shiny locks."
        },
        {
          "name": "Dyson Airwrap Styler",
          "price": "599",
          "image": "https://images.unsplash.com/photo-1526947425960-945c6e72858f",
          "description": "Revolutionize your styling routine with Dyson Airwrap's innovative technology. Coanda effect attracts and wraps hair automatically around barrel. Styles with air, not extreme heat, preventing heat damage. Multiple attachments create curls, waves, smoothness, and volume. Intelligent heat control measures airflow temperature 40 times per second. Includes smoothing brushes, volumizing brush, and curling barrels in multiple sizes. Works on damp hair cutting styling time significantly. Suitable for all hair types and lengths. Negative ions reduce static and flyaways. Storage case keeps attachments organized. This engineering marvel combines hair dryer, curler, and brush into one powerful tool transforming your hair with professional results."
        },
      ],
      "Fragrances": [
        {
          "name": "Chanel No. 5",
          "price": "135",
          "image": "https://images.unsplash.com/photo-1541643600914-78b084683601",
          "description": "Experience timeless elegance with Chanel No. 5, the world's most iconic fragrance. Created in 1921, this revolutionary scent redefined perfumery blending floral and aldehyde notes. Top notes of aldehydes, ylang-ylang, and neroli create sparkling opening. Heart notes of jasmine and rose provide classic femininity. Base notes of vanilla, vetiver, and sandalwood offer warm sensuality. Eau de Parfum concentration provides long-lasting sillage. Elegant glass bottle with minimalist design represents luxury and sophistication. This legendary fragrance adorned Marilyn Monroe and countless icons. More than perfume, No. 5 represents cultural phenomenon and symbol of eternal femininity, elegance, and French luxury."
        },
        {
          "name": "Dior Sauvage",
          "price": "120",
          "image": "https://images.unsplash.com/photo-1541643600914-78b084683601",
          "description": "Embody untamed masculinity with Dior Sauvage's powerful yet refined fragrance. Fresh top notes of Calabrian bergamot provide immediate burst of citrus. Spicy heart notes of Sichuan pepper add distinctive character. Woody base notes of ambroxan create warm, long-lasting trail. Eau de Toilette concentration balances presence without overwhelming. Versatile scent transitions from office to evening seamlessly. Magnetic bottle design mirrors rugged elegance of the fragrance. Created by renowned perfumer François Demachy using noble ingredients. Suitable for all seasons and occasions. This modern classic has become best-selling men's fragrance worldwide, defining contemporary masculinity through olfactory masterpiece."
        },
      ],
    },
    "Cameras": {
      "DSLR Cameras": [
        {
          "name": "Canon EOS 90D",
          "price": "1199",
          "image": "https://images.unsplash.com/photo-1516035069371-29a1b244cc32",
          "description": "Capture professional-quality photos with Canon EOS 90D's versatile DSLR capabilities. 32.5MP APS-C CMOS sensor delivers stunning detail and dynamic range. DIGIC 8 processor enables 10fps continuous shooting capturing fast action. Dual Pixel CMOS AF provides fast, accurate autofocus in live view and video. 4K UHD 30fps video recording with no crop for cinematic results. 45-point all cross-type AF system locks onto subjects instantly. Optical viewfinder offers real-time, lag-free shooting experience. Weather-sealed body withstands challenging conditions. Vari-angle touchscreen enables creative angles and easy menu navigation. This powerful DSLR serves enthusiasts and professionals demanding performance, image quality, and reliability."
        },
        {
          "name": "Nikon D7500",
          "price": "999",
          "image": "https://images.unsplash.com/photo-1516035069371-29a1b244cc32",
          "description": "Elevate your photography with Nikon D7500's impressive enthusiast-level features. 20.9MP DX-format sensor borrowed from flagship D500 delivers excellent image quality. EXPEED 5 processor enables 8fps continuous shooting and 4K UHD video. 51-point AF system with 15 cross-type sensors tracks subjects accurately. Native ISO range up to 51,200 excels in low-light conditions. Tilting touchscreen provides intuitive control and creative framing. Weather-sealed body protects against dust and moisture. SnapBridge connectivity transfers images to smartphone automatically. Battery life delivers approximately 950 shots per charge. This capable DSLR combines performance, handling, and image quality perfect for advancing photographers."
        },
      ],
      "Mirrorless Cameras": [
        {
          "name": "Sony A7 III",
          "price": "1999",
          "image": "https://images.unsplash.com/photo-1502920917128-1aa500764cbd",
          "description": "Experience full-frame excellence with Sony A7 III's groundbreaking mirrorless technology. 24.2MP back-illuminated sensor delivers stunning low-light performance. BIONZ X processor with front-end LSI provides fast processing. 693-phase detection AF points cover 93% of frame. 10fps continuous shooting with AF/AE tracking. 4K HDR video recording with full pixel readout. Five-axis in-body stabilization compensates for camera shake. Dual SD card slots provide backup security. 710-shot battery life surpasses many mirrorless cameras. Weather-sealed magnesium alloy body ensures durability. This versatile full-frame camera revolutionized the market offering professional features at accessible price making it favorite among enthusiasts and professionals."
        },
        {
          "name": "Canon EOS R6",
          "price": "2499",
          "image": "https://images.unsplash.com/photo-1502920917128-1aa500764cbd",
          "description": "Push creative boundaries with Canon EOS R6's cutting-edge mirrorless capabilities. 20.1MP full-frame sensor prioritizes performance over resolution. DIGIC X processor delivers blazing-fast operation. Dual Pixel CMOS AF II with 1,053 AF areas and eye detection. Incredible 20fps electronic shutter and 12fps mechanical shutter. In-body image stabilization provides up to 8 stops of shake correction. 4K 60fps video with Canon Log for professional color grading. Vari-angle touchscreen enables creative angles. Dual card slots with CFexpress and SD compatibility. Weather-sealed body withstands challenging environments. This powerhouse mirrorless camera excels at sports, wildlife, weddings, and video production delivering professional results."
        },
      ],
      "Action Cameras": [
        {
          "name": "GoPro HERO11 Black",
          "price": "399",
          "image": "https://images.unsplash.com/photo-1591488320449-011701bb6704",
          "description": "Capture your adventures with GoPro HERO11 Black's unmatched action camera performance. New larger sensor provides higher resolution and improved low-light performance. 5.3K60 video and 27MP photos deliver stunning detail. HyperSmooth 5.0 gimbal-like stabilization eliminates camera shake. Waterproof to 33ft without housing for worry-free underwater filming. Horizon Lock maintains level footage even when camera rotates 360 degrees. TimeWarp 3.0 creates stabilized time-lapse videos automatically. Night effects mode enhances low-light performance. Voice control operates camera hands-free. Rugged, durable design survives drops, dust, and extreme conditions. Live streaming shares adventures in real-time. This versatile action camera captures life's most exciting moments with broadcast-quality results."
        },
        {
          "name": "DJI Osmo Action 3",
          "price": "329",
          "image": "https://images.unsplash.com/photo-1591488320449-011701bb6704",
          "description": "Document extreme adventures with DJI Osmo Action 3's innovative dual-screen design. Front and rear touchscreens enable easy framing and vlogging. 4K 120fps video captures smooth slow-motion sequences. RockSteady 3.0 and HorizonSteady provide exceptional stabilization. Waterproof to 52ft withstands deep-water activities without housing. Extended battery life provides 160 minutes of continuous 1080p recording. Quick release mounting system attaches to accessories instantly. Cold-resistant design operates in temperatures down to -20°C. Color temperature sensor ensures accurate colors in any lighting. Vertical shooting mode optimized for social media. This tough action camera combines user-friendly features with professional performance for content creators and adventurers."
        },
      ],
      "Camera Drones": [
        {
          "name": "DJI Mini 3 Pro",
          "price": "759",
          "image": "https://images.unsplash.com/photo-1507582020474-9a35b7d455d9",
          "description": "Soar to new heights with DJI Mini 3 Pro's ultra-portable drone under 250g. True vertical shooting captures portraits and social media content perfectly. 4K 60fps video with HDR delivers stunning aerial footage. 48MP photos with RAW support provides professional editing flexibility. Three-way obstacle sensing ensures safe flight in complex environments. 34-minute flight time extends to 47 minutes with Intelligent Flight Battery Plus. ActiveTrack 4.0 follows subjects smoothly with intelligent path planning. FocusTrack combines tracking with automated flight paths. Advanced Return-to-Home brings drone back safely. Folds compact enough for jacket pocket. This mighty mini drone combines portability with flagship features perfect for travelers and content creators."
        },
        {
          "name": "DJI Air 2S",
          "price": "999",
          "image": "https://images.unsplash.com/photo-1507582020474-9a35b7d455d9",
          "description": "Elevate your aerial photography with DJI Air 2S's one-inch CMOS sensor. 20MP photos and 5.4K 30fps video rival professional camera quality. MasterShots creates cinematic footage automatically with a single tap. Advanced panorama mode stitches up to 187 photos for massive 180° images. Four-way obstacle sensing plus APAS 4.0 navigates around obstacles intelligently. 31-minute flight time covers substantial distance per battery. OcuSync 3.0 transmission provides 7.5-mile range and 1080p feed. Hyperlapse mode creates stunning time-lapse sequences from the sky. QuickShots deliver complex cinematic shots effortlessly. This premium compact drone bridges gap between portability and professional capability."
        },
      ],
    },
    "Smart Home": {
      "Smart Lights": [
        {
          "name": "Philips Hue Starter Kit",
          "price": "199",
          "image": "https://images.unsplash.com/photo-1558089687-317c2f9f8531",
          "description": "Transform your home lighting with Philips Hue Starter Kit including hub and bulbs. 16 million colors and 50,000 shades of white light customize ambiance perfectly. Control from anywhere using smartphone app or voice commands. Schedule lights to wake you gently or simulate presence when away. Sync with movies, music, and games for immersive entertainment. Integrate with Alexa, Google Assistant, and Apple HomeKit seamlessly. Bulbs last up to 25,000 hours reducing replacement frequency. Easy installation in existing fixtures requires no special wiring. Expand system with additional bulbs, strips, and accessories. This pioneering smart lighting system revolutionizes home illumination combining convenience, security, and mood-enhancing capabilities."
        },
        {
          "name": "LIFX Color A19",
          "price": "59",
          "image": "https://images.unsplash.com/photo-1558089687-317c2f9f8531",
          "description": "Brighten your space with LIFX Color A19's hub-free smart bulb simplicity. No hub required, connects directly to WiFi for immediate setup. 16 million colors and warm to cool whites (2500-9000K) suit any mood. 1100 lumens brightness matches traditional 75W bulb output. Control via smartphone app, voice assistant, or physical switch. Schedule lighting, create scenes, and automate routines effortlessly. Works with Alexa, Google Assistant, Apple HomeKit, and IFTTT. Energy-efficient LED technology lasts up to 22.8 years based on 3 hours daily use. Integrates with smart home ecosystems for advanced automation. This versatile smart bulb delivers powerful features without additional hardware investment."
        },
      ],
      "Home Security": [
        {
          "name": "Ring Video Doorbell Pro",
          "price": "249",
          "image": "https://images.unsplash.com/photo-1558002038-1055907df827",
          "description": "Secure your entrance with Ring Video Doorbell Pro's advanced features. 1536p HD video provides crystal-clear view of visitors. Advanced motion detection with customizable zones reduces false alerts. Two-way talk with noise cancellation communicates clearly with visitors. Night vision illuminates dark areas automatically. Pre-Roll captures 4 seconds before motion detected. Works with Alexa to announce visitors and show live feed on Echo devices. Hardwired installation ensures constant power and monitoring. Interchangeable faceplates customize appearance to match home. Ring Protect subscription enables video recording and review. This premium video doorbell enhances security while adding smart home convenience to your front door."
        },
        {
          "name": "Arlo Pro 4 Camera",
          "price": "199",
          "image": "https://images.unsplash.com/photo-1558002038-1055907df827",
          "description": "Monitor your property with Arlo Pro 4's wire-free security camera. 2K HDR video with color night vision captures clear details day and night. 160-degree diagonal viewing angle covers wide area. Integrated spotlight deters intruders and enhances video quality. Two-way audio allows communication with visitors or intruders. Smart notifications distinguish between people, animals, vehicles, and packages. Weather-resistant design operates in temperatures from -4°F to 113°F. Magnetic mount enables easy positioning and adjustment. Rechargeable battery lasts up to 6 months per charge. Optional solar panel provides continuous charging. This versatile security camera protects your home with cutting-edge features and flexible installation."
        },
      ],
      "Smart Appliances": [
        {
          "name": "Nest Learning Thermostat",
          "price": "249",
          "image": "https://images.unsplash.com/photo-1558618666-fcd25c85cd64",
          "description": "Optimize home comfort and energy savings with Nest Learning Thermostat. Learns your schedule and temperature preferences within a week. Auto-adjusts to energy-saving temperatures when you're away. Remote control via smartphone app from anywhere. Energy History shows consumption helping reduce bills by average 10-12%. Works with 95% of heating and cooling systems. Compatible with Alexa, Google Assistant for voice control. Farsight display shows information from across the room. Sleek design with metal finish complements modern homes. HVAC monitoring alerts to potential system problems. This intelligent thermostat pays for itself through energy savings while maintaining perfect comfort automatically."
        },
        {
          "name": "iRobot Roomba j7+",
          "price": "799",
          "image": "https://images.unsplash.com/photo-1558618666-fcd25c85cd64",
          "description": "Reclaim your time with iRobot Roomba j7+ featuring revolutionary obstacle avoidance. PrecisionVision Navigation identifies and avoids pet waste, cords, and obstacles. Imprint Smart Mapping learns your home creating customizable room maps. Clean Base Automatic Dirt Disposal empties itself for up to 60 days. 3-Stage Cleaning System lifts, loosens, and eliminates dirt and debris. Edge-Sweeping Brush tackles corners and edges thoroughly. Dual Multi-Surface Rubber Brushes adjust to different floor types. Works with Alexa and Google Assistant for voice commands. Schedule cleaning, set Keep Out Zones, and target specific rooms. This premium robot vacuum combines intelligence with convenience delivering spotless floors effortlessly."
        },
      ],
      "Voice Assistants": [
        {
          "name": "Amazon Echo Dot 5th Gen",
          "price": "49",
          "image": "https://images.unsplash.com/photo-1543512214-318c7553f230",
          "description": "Experience hands-free convenience with Amazon Echo Dot 5th Generation smart speaker. Alexa responds to voice commands for music, information, smart home control, and more. Improved audio delivers clearer vocals and deeper bass than previous generations. Temperature sensor enables Alexa routines based on indoor climate. Tap to snooze alarms or pause music with simple touch. LED display shows time, temperature, or song titles at a glance. Eero built-in extends WiFi coverage up to 1000 square feet. Controls compatible smart home devices with voice commands. Drop In feature allows communication between Echo devices. This affordable smart speaker brings powerful voice assistant capabilities to every room in your home."
        },
        {
          "name": "Google Nest Hub 2nd Gen",
          "price": "99",
          "image": "https://images.unsplash.com/photo-1543512214-318c7553f230",
          "description": "Centralize your smart home control with Google Nest Hub's intuitive display. 7-inch touchscreen shows visual responses to questions and commands. Google Assistant handles voice commands for smart home, music, and information. Sleep Sensing tracks sleep quality using Motion Sense technology without camera. Quick Gestures pause music or silence alarms with hand movements. Photo Frame mode displays Google Photos when not in use. YouTube, Netflix, and streaming services play directly on screen. Morning Routine provides personalized overview of weather, commute, and calendar. Matches décor with fabric-covered design in multiple colors. This versatile smart display combines information hub with entertainment center and sleep tracker."
        },
      ],
    },
    "Kitchen": {
      "Appliances": [
        {
          "name": "KitchenAid Stand Mixer",
          "price": "379",
          "image": "https://images.unsplash.com/photo-1556909172-54557c7e4fb7",
          "description": "Unleash culinary creativity with KitchenAid Stand Mixer's iconic design and power. 325-watt motor handles heavy doughs and large batches effortlessly. Tilt-head design provides easy access to bowl and attachments. 5-quart stainless steel bowl with comfortable handle holds ample ingredients. Planetary mixing action reaches every corner of bowl for thorough mixing. 10 speeds from gentle folding to high-speed whipping. Includes wire whip, flat beater, and dough hook for versatile preparation. Hub attachment port accepts over 15 optional attachments. Comes in dozens of colors matching any kitchen décor. This legendary kitchen workhorse represents heirloom-quality tool transforming baking and cooking for generations."
        },
        {
          "name": "Ninja Foodi Air Fryer",
          "price": "159",
          "image": "https://images.unsplash.com/photo-1556909172-54557c7e4fb7",
          "description": "Revolutionize cooking with Ninja Foodi Air Fryer's pressure cooker combination. TenderCrisp Technology pressure cooks then air crisps for ultimate texture. 6.5-quart capacity feeds family of four to six people. Air fry, pressure cook, slow cook, steam, sear, and bake in one appliance. Reaches up to 75% less fat than traditional frying methods. Crisping lid includes powerful fan for golden results. Pressure cooking reduces cooking time up to 70% compared to traditional methods. Easy-to-clean ceramic-coated pot and dishwasher-safe components. Recipe book included with 45 chef-created recipes. This versatile countertop cooker replaces multiple appliances saving space while expanding culinary possibilities."
        },
      ],
      "Utensils": [
        {
          "name": "Professional Knife Set",
          "price": "129",
          "image": "https://images.unsplash.com/photo-1593618998160-e34014e67546",
          "description": "Prepare ingredients like a chef with this professional-grade knife set. High-carbon German stainless steel blades resist corrosion and staining. Precision-forged construction ensures perfect balance and control. Full tang design provides strength and durability. Ergonomic handles offer comfortable grip during extended use. Set includes chef's knife, bread knife, utility knife, paring knife, and kitchen shears. Triple-riveted handles withstand rigorous professional use. Hand-sharpened edges provide razor-sharp precision. Comes with wooden storage block protecting blades safely. Hand-wash recommended to maintain edge and finish. This comprehensive knife set delivers professional performance for serious home cooks demanding quality and longevity."
        },
        {
          "name": "Stainless Steel Utensil Set",
          "price": "49",
          "image": "https://images.unsplash.com/photo-1593618998160-e34014e67546",
          "description": "Equip your kitchen with this essential stainless steel utensil set. Heavy-gauge stainless steel construction resists rust, corrosion, and warping. Includes spatula, slotted spoon, serving spoon, ladle, pasta fork, and whisk. Heat-resistant up to 480°F suitable for high-temperature cooking. Satin-finish handles provide secure, comfortable grip. Hanging loops enable convenient storage on hooks or racks. Non-reactive material won't alter food flavors or colors. Dishwasher-safe for easy cleanup. Seamless construction prevents food and bacteria buildup. Weighted design provides balanced control during cooking. This durable utensil set provides professional functionality for everyday cooking making meal preparation more efficient and enjoyable."
        },
      ],
      "Cookware": [
        {
          "name": "Le Creuset Dutch Oven",
          "price": "399",
          "image": "https://images.unsplash.com/photo-1584990347449-81e72a66c89a",
          "description": "Create culinary masterpieces with Le Creuset's iconic cast iron Dutch oven. Enameled cast iron distributes heat evenly and retains it exceptionally well. 5.5-quart capacity perfect for soups, stews, roasts, and bread baking. Oven-safe up to 500°F with stainless steel knob. Durable enamel resists chipping, staining, and dulling. Interior enamel needs no seasoning and cleans up easily. Suitable for all cooktops including induction. Tight-fitting lid seals in moisture creating tender, flavorful results. Available in signature vibrant colors adding beauty to kitchen. Backed by limited lifetime warranty. This heirloom-quality cookware passes between generations becoming more beloved with each use and recipe."
        },
        {
          "name": "All-Clad Stainless Steel Pan",
          "price": "249",
          "image": "https://images.unsplash.com/photo-1584990347449-81e72a66c89a",
          "description": "Experience professional-grade performance with All-Clad's legendary stainless steel pan. Three-ply bonded construction features aluminum core between stainless steel layers. Superior heat conductivity eliminates hot spots ensuring even cooking. 12-inch diameter accommodates large portions and multiple items. Stainless steel cooking surface won't react with food maintaining pure flavors. Flared edges facilitate easy pouring and turning. Riveted stainless steel handle stays cool on stovetop. Dishwasher-safe though hand-washing recommended for longevity. Oven and broiler-safe up to 600°F. Compatible with all cooktops including induction. This premium pan represents professional equipment delivering restaurant-quality results in home kitchens for decades."
        },
      ],
      "Kitchen Storage": [
        {
          "name": "OXO Airtight Container Set",
          "price": "79",
          "image": "https://images.unsplash.com/photo-1595428773683-b0c9c5f35e81",
          "description": "Organize your pantry with OXO Good Grips airtight container set. Push-button mechanism creates airtight seal with single press. Durable, BPA-free construction ensures food safety and longevity. Crystal-clear containers identify contents at a glance. Modular shapes stack neatly maximizing storage space. Rounded corners facilitate easy pouring and scooping. Wide openings accommodate large utensils and measuring cups. Pop-off lids come apart for thorough cleaning. Dishwasher-safe for convenient maintenance. Set includes various sizes storing everything from flour to cereal. Extends freshness of dry goods significantly. These practical containers transform chaotic pantries into organized, efficient storage systems protecting ingredients while looking beautiful."
        },
        {
          "name": "Mason Jar Storage Set",
          "price": "39",
          "image": "https://images.unsplash.com/photo-1595428773683-b0c9c5f35e81",
          "description": "Store ingredients sustainably with this charming mason jar storage set. Authentic mason jars with two-piece lids create reliable seals. Clear glass displays contents beautifully while allowing inventory checks. Various sizes accommodate different ingredients from spices to pasta. Wide mouths enable easy filling and scooping. Dishwasher-safe glass and lids simplify cleaning. Reusable and recyclable promoting eco-friendly kitchen practices. Chalkboard labels and marker included for easy identification. Jars suitable for canning, preserving, and food storage. Classic design adds farmhouse charm to kitchens. Stack efficiently in pantries or display openly on shelves. This timeless storage solution combines functionality with aesthetic appeal at affordable price."
        },
      ],
    },
    "Sports": {
      "Fitness Equipment": [
        {
          "name": "Bowflex Dumbbells 552",
          "price": "349",
          "image": "https://images.unsplash.com/photo-1517836357463-d25dfeac3438",
          "description": "Replace entire dumbbell rack with Bowflex SelectTech 552 adjustable dumbbells. Dial system adjusts weight from 5 to 52.5 lbs in 2.5-lb increments. Compact design saves space replacing 15 sets of weights. Durable molding surrounds metal plates reducing noise. Includes free Bowflex SelectTech App with workout tracking and trainer-led programs. Weight range suitable for beginners through advanced lifters. Quick weight changes between exercises maintain workout momentum. Ergonomic handles provide secure, comfortable grip. Two-year warranty on weight adjustment mechanism. Space-efficient storage base available separately. These innovative adjustable dumbbells deliver complete home gym strength training in compact, affordable package perfect for apartments or home gyms."
        },
        {
          "name": "Peloton Bike+",
          "price": "2495",
          "image": "https://images.unsplash.com/photo-1517836357463-d25dfeac3438",
          "description": "Transform fitness routine with Peloton Bike+ featuring rotating touchscreen and Auto-Follow resistance. 23.8-inch HD touchscreen swivates 360 degrees for off-bike workouts. Auto-Follow automatically adjusts resistance matching instructor's cues. Apple GymKit integration syncs metrics with Apple Watch. Upgraded sound system delivers immersive audio without headphones. Adjustable seat and handlebars accommodate riders 4'11\" to 6'4\". Cycling shoes with Look Delta cleats included. Access thousands of live and on-demand classes with Peloton membership. Instructors motivate and challenge at all fitness levels. Track progress with detailed performance metrics. This premium connected fitness bike brings boutique studio experience home building strength, endurance, and community."
        },
      ],
      "Outdoor Sports": [
        {
          "name": "Trek Mountain Bike",
          "price": "899",
          "image": "https://images.unsplash.com/photo-1576435728678-68d0fbf94e91",
          "description": "Conquer trails with Trek's versatile mountain bike built for adventure. Aluminum frame balances strength with lightweight performance. 29-inch wheels roll over obstacles maintaining momentum on rough terrain. Front suspension fork absorbs impacts providing comfortable ride. 21-speed Shimano drivetrain tackles steep climbs and fast descents. Hydraulic disc brakes deliver reliable stopping power in all conditions. Puncture-resistant tires grip varied surfaces confidently. Adjustable seat post customizes fit for different riders. Comes partially assembled requiring minimal setup. Suitable for intermediate riders exploring cross-country and trail riding. This capable mountain bike opens door to off-road adventures combining reliability with performance at accessible price point."
        },
        {
          "name": "Wilson Tennis Racket",
          "price": "149",
          "image": "https://images.unsplash.com/photo-1576435728678-68d0fbf94e91",
          "description": "Improve your game with Wilson's player-friendly tennis racket. Oversized head provides large sweet spot increasing forgiveness on off-center hits. Lightweight graphite construction enables faster swing speeds. Power-optimized design helps generate pace effortlessly. Comfortable grip reduces vibration and hand fatigue. Pre-strung and ready to play out of the package. Suitable for beginner to intermediate players developing skills. Durable frame withstands regular play and practice. Comes with protective cover. Wilson's legendary quality ensures consistent performance. This approachable racket builds confidence on court making tennis more enjoyable while supporting skill development through forgiving, powerful design perfect for recreational players."
        },
      ],
      "Indoor Games": [
        {
          "name": "Spalding Basketball",
          "price": "29",
          "image": "https://images.unsplash.com/photo-1546519638-68e109498ffc",
          "description": "Perfect your skills with Spalding's official-size basketball. Premium composite leather cover provides excellent grip and control. Official NBA size and weight for authentic play experience. Deep channel design improves ball handling and shooting accuracy. Suitable for indoor and outdoor courts with all-surface durability. Shipped inflated and game-ready. Spalding's legendary quality trusted by professionals worldwide. Consistent bounce and flight characteristics build muscle memory. Withstands regular play maintaining shape and performance. Available in classic orange color. This reliable basketball serves pickup games, practice sessions, and competitive play delivering authentic feel and durability expected from industry-leading brand."
        },
        {
          "name": "Table Tennis Set",
          "price": "79",
          "image": "https://images.unsplash.com/photo-1546519638-68e109498ffc",
          "description": "Bring competitive fun home with complete table tennis set. Includes four premium paddles with rubber surfaces providing excellent spin control. Six three-star competition balls deliver consistent bounce. Retractable net with adjustable tension fits tables up to 75 inches wide. Paddles feature comfortable contoured handles reducing hand fatigue. Storage case protects equipment when not in use. Suitable for recreational and competitive play. ITTF-approved specifications ensure authentic playing experience. Paddles provide good balance between control and speed. Perfect for family game nights or serious practice. This comprehensive set provides everything needed to enjoy table tennis at home developing hand-eye coordination while creating lasting memories."
        },
      ],
      "Team Sports": [
        {
          "name": "Adidas Soccer Ball",
          "price": "39",
          "image": "https://images.unsplash.com/photo-1574629810360-7efbbe195018",
          "description": "Dominate the pitch with Adidas's official-size soccer ball. Machine-stitched construction ensures durability through countless matches. Thermally-bonded seamless surface provides true flight and consistent touch. Butyl bladder maintains air pressure and shape over time. Size 5 regulation dimensions for adult players. Distinctive design enhances visibility tracking ball movement. Suitable for grass, turf, and training surfaces. FIFA Quality-approved specifications. Responsive feel develops technical skills. Ships slightly deflated requiring inflation to proper pressure. Adidas's legendary football heritage ensures authentic performance. This reliable soccer ball serves training sessions, recreational games, and competitive matches delivering consistent quality expected from world's leading football brand."
        },
        {
          "name": "Nike Football",
          "price": "49",
          "image": "https://images.unsplash.com/photo-1574629810360-7efbbe195018",
          "description": "Experience American football with Nike's official-size game ball. Composite leather cover provides excellent grip in all weather conditions. Traditional laces enable secure handling and accurate throwing. Official size and weight meets regulation standards. Inflated bladder maintains proper shape and air retention. Textured surface improves control for throwing and catching. Suitable for recreational and competitive play. Durable construction withstands rigorous use on grass or turf. Ships inflated and game-ready. Classic design features Nike's iconic branding. This quality football serves backyard games, practice, and organized leagues delivering reliable performance and durability. Perfect for players of all skill levels enjoying America's favorite sport."
        },
      ],
    },
    "Books": {
      "Fiction": [
        {
          "name": "Project Hail Mary",
          "price": "15",
          "image": "https://images.unsplash.com/photo-1544947950-fa07a98d237f",
          "description": "Embark on thrilling space adventure with Andy Weir's Project Hail Mary. Lone astronaut awakens on spacecraft with no memory of his mission. Must solve impossible problem to save humanity from extinction. Combines hard science fiction with humor and heart. Weir's signature meticulous research makes fiction feel real. Fast-paced plot keeps pages turning late into night. Unexpected friendship provides emotional core to scientific adventure. Audiobook narrated brilliantly by Ray Porter. Perfect for fans of The Martian seeking another clever, optimistic survival story. Critics praise ingenious problem-solving and character development. This standalone novel delivers satisfying conclusion making it accessible to new readers while delighting existing fans of intelligent science fiction."
        },
        {
          "name": "The Midnight Library",
          "price": "17",
          "image": "https://images.unsplash.com/photo-1544947950-fa07a98d237f",
          "description": "Explore infinite possibilities in Matt Haig's philosophical The Midnight Library. Nora Seed discovers magical library between life and death. Each book represents different life path she could have taken. Thought-provoking exploration of regret, choice, and what makes life worth living. Haig's compassionate writing addresses mental health with sensitivity and hope. Reminds readers that every life contains potential for meaning and joy. Alternately heartbreaking and uplifting with profound insights. Short, accessible chapters make it hard to put down. Resonates with anyone who's questioned their life choices. International bestseller translated into over 40 languages. This contemporary fable offers comfort and inspiration making it perfect book club selection."
        },
      ],
      "Non-Fiction": [
        {
          "name": "Atomic Habits",
          "price": "16",
          "image": "https://images.unsplash.com/photo-1589998059171-988d887df646",
          "description": "Transform your life with James Clear's Atomic Habits behavioral science guide. Reveals how tiny changes compound into remarkable results over time. Four-step framework makes building good habits and breaking bad ones systematic. Backed by scientific research and real-world examples. Practical strategies apply to health, productivity, relationships, and more. Easy-to-implement advice without overwhelming lifestyle overhaul. Clear's writing style makes complex concepts accessible and actionable. Includes habit tracker and templates for implementation. Millions of copies sold worldwide with enthusiastic reader reviews. Habits shape identity and identity shapes habits in virtuous cycle. This transformative book provides roadmap to lasting change through small, consistent improvements perfect for anyone seeking personal growth."
        },
        {
          "name": "Sapiens",
          "price": "18",
          "image": "https://images.unsplash.com/photo-1589998059171-988d887df646",
          "description": "Understand humanity's journey with Yuval Noah Harari's groundbreaking Sapiens. Traces human history from Stone Age to modern technological age. Explores how Homo sapiens came to dominate the planet. Challenges assumptions about progress, happiness, and human nature. Interdisciplinary approach combines history, biology, philosophy, and economics. Provocative questions about future of humanity and artificial intelligence. International bestseller praised by Bill Gates and Barack Obama. Accessible writing makes complex topics engaging for general readers. Sparks conversations about what it means to be human. Part of trilogy including Homo Deus and 21 Lessons. This mind-expanding book reframes everything you thought you knew about human history and our place in the world."
        },
      ],
      "Comics": [
        {
          "name": "Spider-Man Vol 1",
          "price": "19",
          "image": "https://images.unsplash.com/photo-1612036782180-6f0b6cd846fe",
          "description": "Swing into action with classic Spider-Man Volume 1 collecting iconic stories. Features early adventures of Peter Parker discovering his powers. Stan Lee and Steve Ditko's groundbreaking collaboration defined superhero. Introduces beloved characters including Mary Jane, Green Goblin, and Doctor Octopus. Timeless stories about responsibility, identity, and adolescence. Beautifully restored artwork preserves original colors and details. Essential reading for understanding Spider-Man's cultural impact. Appeals to new readers and longtime fans alike. Includes bonus creator interviews and historical context. High-quality printing on premium paper stock. This collection preserves comic book history making foundational stories accessible to modern audiences discovering why Spider-Man remains beloved after six decades."
        },
        {
          "name": "Batman: Year One",
          "price": "17",
          "image": "https://images.unsplash.com/photo-1612036782180-6f0b6cd846fe",
          "description": "Witness Batman's origin in Frank Miller's definitive Year One graphic novel. Gritty reimagining of Bruce Wayne's first year as vigilante. Parallel stories of Batman and Jim Gordon arriving in corrupt Gotham. David Mazzucchelli's art creates atmospheric noir aesthetic. Influenced every Batman adaptation including Christopher Nolan films. Explores themes of justice, corruption, and determination. Mature storytelling treats readers with intelligence and sophistication. Relatively short, focused narrative makes it accessible entry point. Considered one of greatest Batman stories ever told. Digital and physical formats available. This essential graphic novel redefined the Dark Knight for modern era combining crime fiction with superhero mythology creating template for contemporary superhero storytelling."
        },
      ],
      "Educational": [
        {
          "name": "Python Crash Course",
          "price": "35",
          "image": "https://images.unsplash.com/photo-1497633762265-9d179a990aa6",
          "description": "Master programming with Python Crash Course by Eric Matthes. Comprehensive introduction takes absolute beginners to confident coders. Hands-on project-based approach builds practical skills immediately. First half covers Python fundamentals including variables, functions, and data structures. Second half applies knowledge through three substantial projects. Build arcade game, data visualization, and web application from scratch. Clear explanations with plenty of examples and exercises. No prior programming experience required. Updated edition covers Python 3 best practices. Readers praise accessible teaching style and practical focus. Includes online resources and community support. This bestselling programming book transforms curious learners into capable programmers through engaging, practical instruction perfect for self-study or classroom use."
        },
        {
          "name": "The Feynman Lectures",
          "price": "45",
          "image": "https://images.unsplash.com/photo-1497633762265-9d179a990aa6",
          "description": "Learn physics from legendary Richard Feynman's renowned lecture series. Complete collection of groundbreaking lectures delivered at Caltech. Covers mechanics, radiation, heat, electromagnetism, and quantum mechanics. Feynman's intuitive explanations make complex concepts accessible. Beautiful illustrations and diagrams enhance understanding. Represents gold standard in physics education for over 50 years. Suitable for students, educators, and curious minds. Feynman's enthusiasm for physics shines through every page. Now available free online but print edition worth owning. Three-volume set covers undergraduate physics curriculum comprehensively. This timeless educational resource teaches not just physics but how to think like physicist, making it invaluable reference for anyone passionate about understanding natural world."
        },
      ],
    },
    "Toys": {
      "Kids Toys": [
        {
          "name": "LEGO City Set",
          "price": "49",
          "image": "https://images.unsplash.com/photo-1587654780291-39c9404d746b",
          "description": "Spark imagination with LEGO City construction set filled with creative possibilities. Includes multiple minifigures representing diverse community members. Build police station, fire station, or bustling city scenes. High-quality plastic bricks connect securely and separate easily. Compatible with all other LEGO sets for expanded building options. Encourages fine motor skills, spatial reasoning, and creative problem-solving. Step-by-step instructions guide construction with clear illustrations. Finished models withstand active play sessions. Safe, non-toxic materials meet strict toy safety standards. Suitable for ages 6 and up. LEGO's legendary quality ensures pieces last for generations. This engaging construction set provides hours of imaginative play while developing important cognitive and motor skills."
        },
        {
          "name": "Hot Wheels Track Set",
          "price": "39",
          "image": "https://images.unsplash.com/photo-1587654780291-39c9404d746b",
          "description": "Experience high-speed thrills with Hot Wheels epic track set. Includes launcher propelling cars through loops, jumps, and stunts. Multiple track configurations encourage experimentation and creativity. Comes with exclusive die-cast Hot Wheels car. Durable plastic track pieces snap together securely. Gravity-defying designs defy expectations with physics-based fun. Bright colors and exciting themes captivate young racers. Easy assembly with clear instructions for parents. Expandable with additional track sets and accessories. Encourages hand-eye coordination and cause-effect understanding. Suitable for ages 4 and up. Hot Wheels' 50-year legacy continues with innovative designs. This action-packed track set delivers exciting racing adventures promoting creativity and active play."
        },
      ],
      "Puzzles": [
        {
          "name": "1000 Piece Jigsaw",
          "price": "24",
          "image": "https://images.unsplash.com/photo-1587654780291-39c9404d746b",
          "description": "Challenge your mind with beautiful 1000-piece jigsaw puzzle. Stunning photography or artwork creates engaging visual experience. Premium-quality pieces with precision-cut interlocking fit. Anti-glare, linen-textured finish reduces eye strain during assembly. Thick, durable cardboard withstands repeated handling. Reference poster included showing completed image. Promotes problem-solving, spatial awareness, and patience. Meditative activity reduces stress and anxiety. Perfect solo endeavor or collaborative family project. Completed puzzle measures approximately 27x19 inches suitable for framing. Various themes available including landscapes, art, and wildlife. This satisfying puzzle provides screen-free entertainment while exercising brain and creating sense of accomplishment upon completion."
        },
        {
          "name": "3D Crystal Puzzle",
          "price": "29",
          "image": "https://images.unsplash.com/photo-1587654780291-39c9404d746b",
          "description": "Build mesmerizing sculpture with innovative 3D crystal puzzle. Translucent plastic pieces interlock creating three-dimensional design. LED base illuminates completed puzzle with beautiful glow. Challenging assembly requires spatial thinking and patience. No glue needed - pieces hold together through clever engineering. Various designs including animals, landmarks, and geometric shapes. Finished puzzle becomes decorative display piece. Instructions provide numbered piece guidance. Develops problem-solving and fine motor skills. Suitable for teens and adults seeking unique puzzle challenge. Makes impressive gift for puzzle enthusiasts. This contemporary twist on traditional puzzles combines mental challenge with artistic result creating functional sculpture that showcases accomplishment beautifully."
        },
      ],
      "Board Games": [
        {
          "name": "Settlers of Catan",
          "price": "44",
          "image": "https://images.unsplash.com/photo-1610890716171-6b1bb98ffd09",
          "description": "Build your empire in Settlers of Catan's award-winning strategy game. Players collect resources, trade, and build settlements on island. Modular board creates different layout every game ensuring replayability. Balance strategy, negotiation, and luck for victory. Suitable for 3-4 players with expansion accommodating more. Average game lasts 60-90 minutes perfect for game night. Introduces complex strategy in accessible, engaging way. Gateway game bringing new players into hobby gaming. Multiple expansions and variations available. Translated into over 30 languages worldwide. Winner of prestigious Spiel des Jahres award. This modern classic board game has sold over 30 million copies creating countless memories through strategic gameplay and social interaction."
        },
        {
          "name": "Ticket to Ride",
          "price": "49",
          "image": "https://images.unsplash.com/photo-1610890716171-6b1bb98ffd09",
          "description": "Journey across country in Ticket to Ride's railway adventure game. Collect train cards and claim routes connecting cities across map. Beautiful illustrated board showcases North American railway network. Simple rules learn in minutes with strategic depth emerging. Suitable for families and serious gamers alike. 2-5 players compete or work toward individual goals. Games typically last 30-60 minutes ideal for various occasions. Balance completing routes while blocking opponents strategically. Multiple versions explore different regions and time periods. Winner of multiple game of the year awards. Educational geography component teaches cities and connections. This beloved board game combines accessibility with engaging strategy creating perfect introduction to modern board gaming."
        },
      ],
      "Learning Toys": [
        {
          "name": "LeapFrog Learning Tablet",
          "price": "59",
          "image": "https://images.unsplash.com/photo-1587654780291-39c9404d746b",
          "description": "Accelerate learning with LeapFrog's educational tablet designed for young minds. Age-appropriate content teaches reading, math, science, and creativity. Over 20 pre-loaded apps with ability to download more. Durable, kid-tough design withstands drops and spills. 7-inch shatter-safe screen perfect for small hands. Parental controls manage content and screen time. Rechargeable battery provides hours of learning. Wi-Fi connectivity enables content updates and downloads. Progress tracking shows skill development across subjects. Motivates learning through games, videos, and activities. Suitable for ages 3-9 with content adapting to skill level. This educational tablet makes learning fun while giving parents peace of mind about screen time quality."
        },
        {
          "name": "Osmo Genius Kit",
          "price": "99",
          "image": "https://images.unsplash.com/photo-1587654780291-39c9404d746b",
          "description": "Blend physical play with digital learning using Osmo Genius Kit. iPad-based system recognizes physical objects through reflective AI technology. Five games teach math, spelling, problem-solving, creativity, and physics. Tangram pieces, number tiles, and letter tiles included. Hands-on interaction makes screen time active rather than passive. Adaptive difficulty adjusts to child's skill level automatically. Multiplayer modes encourage cooperative and competitive play. Storage system keeps pieces organized. Compatible with most iPads using included base. Suitable for ages 6-10 across various subjects. Award-winning educational tool used in thousands of classrooms. This innovative learning system revolutionizes educational play combining physical manipulation with digital feedback for engaging, effective learning experience."
        },
      ],
    },
    "Others": {
      "Office Supplies": [
        {
          "name": "HP LaserJet Printer",
          "price": "199",
          "image": "https://images.unsplash.com/photo-1612815154858-60aa4c59eaa6",
          "description": "Boost productivity with HP LaserJet's reliable wireless monochrome printer. Fast printing up to 30 pages per minute handles heavy workloads. Automatic two-sided printing saves paper and reduces costs. 250-sheet input tray minimizes refill interruptions. Wireless connectivity prints from smartphones, tablets, and computers. HP Smart app enables mobile printing and scanning. Energy-efficient design reduces power consumption. Quiet operation won't disturb office environment. Genuine HP toner cartridges deliver consistent quality. Compact design fits on desk or shelf easily. Ideal for home offices and small businesses. Network-ready for multiple user access. This dependable laser printer provides professional-quality documents with low cost per page making it smart investment for printing needs."
        },
        {
          "name": "Paper Shredder",
          "price": "79",
          "image": "https://images.unsplash.com/photo-1612815154858-60aa4c59eaa6",
          "description": "Protect sensitive information with cross-cut paper shredder. Shreds up to 12 sheets simultaneously into tiny particles. Cross-cut security level suitable for confidential documents. 5-gallon pull-out bin with viewing window shows capacity. Continuous run time handles large shredding projects. Quiet operation minimizes office disruption. Auto-start and stop sensor simplifies operation. Safety lock prevents accidental activation. Shreds credit cards, staples, and paper clips. Overheat protection extends motor life. Compact design fits under desk easily. Easy-empty bin with handle simplifies disposal. This reliable shredder gives peace of mind protecting personal and business information from identity theft while maintaining organized, secure workspace."
        },
      ],
      "Pet Supplies": [
        {
          "name": "Automatic Pet Feeder",
          "price": "89",
          "image": "https://images.unsplash.com/photo-1548199973-03cce0bbc87b",
          "description": "Maintain pet's feeding schedule with programmable automatic feeder. Schedule up to 4 meals daily with customizable portion sizes. 6-liter capacity holds enough food for multiple days. Voice recorder plays your message at meal times. Dual power supply with backup batteries prevents missed meals. Stainless steel bowl removes for easy cleaning. Secure lid prevents pets from accessing food prematurely. Works with dry food and treats. Suitable for cats and small to medium dogs. LCD display shows time and portions clearly. Maintains consistent feeding schedule even when away. This smart pet feeder ensures pets eat regularly and properly whether you're home, at work, or traveling providing peace of mind for pet owners."
        },
        {
          "name": "Pet Camera with Treat",
          "price": "149",
          "image": "https://images.unsplash.com/photo-1548199973-03cce0bbc87b",
          "description": "Stay connected with pets using interactive camera with treat dispenser. 1080p HD camera with night vision monitors pets 24/7. Two-way audio lets you talk to and hear your pet. Toss treats remotely rewarding good behavior or getting attention. Motion and sound alerts notify you of activity. Wide-angle lens captures entire room. Works with Alexa for voice control. Records videos automatically when motion detected. Cloud storage saves footage for later viewing. Easy setup connects to WiFi in minutes. Compatible with iOS and Android apps. This innovative pet camera combines monitoring with interaction reducing separation anxiety while keeping you connected to furry friends throughout the day."
        },
      ],
      "Travel Gear": [
        {
          "name": "Samsonite Luggage Set",
          "price": "299",
          "image": "https://images.unsplash.com/photo-1565026057447-bc90a3dceb87",
          "description": "Travel confidently with Samsonite's durable three-piece luggage set. Includes carry-on, medium, and large checked bags. Hardside polycarbonate shell protects contents from impacts. Four multi-directional spinner wheels glide smoothly in any direction. Telescoping handle adjusts to comfortable height. TSA-approved locks secure zippers. Expandable design adds packing capacity when needed. Fully-lined interior with organization pockets. Lightweight construction maximizes packing weight allowance. Scratch-resistant textured finish maintains appearance. Ten-year limited warranty demonstrates quality confidence. Available in multiple colors. Nests together for space-saving storage. This comprehensive luggage set withstands frequent travel while protecting belongings making it reliable companion for business trips and vacations."
        },
        {
          "name": "Travel Backpack",
          "price": "79",
          "image": "https://images.unsplash.com/photo-1565026057447-bc90a3dceb87",
          "description": "Explore world with versatile travel backpack designed for adventures. 40-liter capacity holds clothing and gear for multi-day trips. Airline carry-on compliant dimensions avoid baggage fees. Multiple compartments organize electronics, clothes, and accessories. Padded laptop sleeve protects devices up to 17 inches. Lockable zippers deter theft in crowded areas. Breathable back panel and padded straps ensure comfort. Water-resistant fabric protects contents from rain. Luggage strap slides over rolling suitcase handles. Hidden pockets secure valuables. Durable construction withstands rugged travel. Converts to briefcase style when needed. This multifunctional travel backpack adapts to various travel styles from business trips to backpacking adventures."
        },
      ],
      "Miscellaneous": [
        {
          "name": "Portable Power Bank",
          "price": "39",
          "image": "https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5",
          "description": "Never run out of battery with high-capacity portable power bank. 20,000mAh capacity charges smartphones multiple times. Dual USB ports charge two devices simultaneously. Fast-charging technology powers devices quickly. LED indicators show remaining battery level. Compact, portable design fits in bag or pocket. Built-in safety features prevent overcharging and overheating. Compatible with all USB-powered devices. Includes USB-C and micro-USB input options. Recharges fully in approximately 6-8 hours. Ideal for travel, camping, emergencies. Durable housing protects internal components. This essential portable charger ensures devices stay powered throughout busy days and adventures eliminating battery anxiety and keeping you connected always."
        },
        {
          "name": "USB-C Hub 7-in-1",
          "price": "49",
          "image": "https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5",
          "description": "Expand laptop connectivity with versatile USB-C hub featuring seven ports. HDMI port supports 4K output to external displays. Three USB 3.0 ports transfer data at high speeds. SD and microSD card readers access camera and phone storage. USB-C PD charging port powers laptop while using hub. Aluminum housing dissipates heat efficiently. Compact, portable design perfect for travel. Plug-and-play operation requires no drivers or software. Compatible with MacBook, Chromebook, and USB-C laptops. LED indicator shows power status. Cable length provides flexible positioning. This essential adapter transforms single USB-C port into complete workstation enabling productivity with multiple peripherals and displays simultaneously."
        },
      ],
    },
  };

  /// 🔹 Firestore seeding logic
  Future<void> seedFirestore() async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    final random = Random();

    setState(() {
      _isLoading = true;
      _statusMessage = "Seeding Firestore data...";
    });

    try {
      // Seed categories with subcategories
      for (var category in categories) {
        await firestore.collection('categories').doc(category['label']).set({
          'label': category['label'],
          'icon': category['icon'],
          'subcategories': category['subcategories'],
        });
      }

      // Seed products (if you have subcategoriesProducts data)
      int totalProducts = 0;
      for (var category in subcategoriesProducts.keys) {
        final subcats = subcategoriesProducts[category]!;
        for (var subcat in subcats.keys) {
          final products = subcats[subcat]!;
          for (var product in products) {
            final numericPrice = double.tryParse(product['price'].toString()) ?? 0;

            await firestore.collection('products').add({
              "name": product['name'],
              "price": numericPrice,
              "image": product['image'],
              "description": product['description'],
              "category": category,
              "subcategory": subcat,
              "rating": 3 + random.nextDouble() * 2, // 3.0–5.0
              "sold": random.nextInt(200) + 1,
              "timestamp": FieldValue.serverTimestamp(),
            });
            totalProducts++;
          }
        }
      }

      setState(() {
        _isLoading = false;
        _statusMessage = "✅ Seeded successfully! ($totalProducts products)";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Firestore seeding complete!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = "❌ Error: $e";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error seeding: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF142861), Colors.black],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFF8A2BE2)],
                  ).createShader(bounds),
                  child: const Text(
                    "Firestore Seeder",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  _statusMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 40),
                ScaleTransition(
                  scale: _glowAnimation,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFF8A2BE2)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFD700).withOpacity(0.6),
                          blurRadius: 25,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 48, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: _isLoading ? null : seedFirestore,
                      child: _isLoading
                          ? const CircularProgressIndicator(
                        valueColor:
                        AlwaysStoppedAnimation<Color>(Colors.white),
                      )
                          : const Text(
                        "Seed Firestore Data",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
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