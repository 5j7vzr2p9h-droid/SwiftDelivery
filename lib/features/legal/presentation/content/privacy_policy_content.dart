import '../../../../config/brand/app_brand.dart';
import '../../../../core/utils/app_locales.dart';

/// The privacy policy shown in the app, written here rather than loaded so it's readable offline and by the stores'
/// reviewers. Keep it in step with what the app does with the rider's data, and with the store listings' data forms
/// (Google Play's Data safety, the App Store's App Privacy), then move [lastUpdated] forward.
final class const PrivacyPolicyContent({
  required final String lastUpdated,
  required final String introduction,
  required final List<PolicySection> sections
}){

  /// In the app's language, English for any other.
  static PrivacyPolicyContent of(String languageCode)
  => languageCode == AppLocales.ar ? _arabic : _english;

  static const PrivacyPolicyContent _arabic = PrivacyPolicyContent(
    lastUpdated: "آخر تحديث: 7 ديسمبر 2026",
    introduction: "توضح سياسة الخصوصية هذه كيف يجمع تطبيق ${AppBrand.name} («التطبيق» أو «نحن») بياناتك ويستخدمها ويحميها "
      "ويشاركها. التطبيق مخصص لطياري التوصيل العاملين لدى المطاعم وفروعها المتعاقدة معنا، ولا يمكن إنشاء حساب من خلاله، "
      "إذ تُنشئ الإدارة حساب كل طيار. باستخدامك للتطبيق فإنك توافق على ما ورد في هذه السياسة.",
    sections: <PolicySection>[
      PolicySection(
        title: "1. البيانات التي نجمعها",
        blocks: <PolicyBlock>[
          PolicyBullet(
            label: "بيانات الحساب",
            text: "اسمك واسم المستخدم ورقم هاتفك والفرع الذي تعمل معه وصورتك الشخصية إن وُجدت، وتُدخلها إدارة جهة عملك."
          ),
          PolicyBullet(
            label: "بيانات تسجيل الدخول",
            text: "اسم المستخدم وكلمة المرور، وتُرسل مشفرة إلى خوادمنا للتحقق من هويتك فقط، ولا تُحفظ كلمة المرور على جهازك."
          ),
          PolicyBullet(
            label: "الموقع الدقيق",
            text: "إحداثيات موقعك وسرعتك واتجاه حركتك ودقة القراءة ووقتها، طوال فترة تسجيلك الدخول، بما في ذلك عندما يعمل "
              "التطبيق في الخلفية أو تكون الشاشة مقفلة. التفاصيل في البند 2."
          ),
          PolicyBullet(
            label: "بيانات الطلبات والتوصيل",
            text: "الطلبات المسندة إليك وحالاتها، وأسباب عدم التسليم والملاحظات التي تكتبها، والمبالغ التي تحصّلها "
              "والتسويات وكشف حسابك."
          ),
          PolicyBullet(
            label: "معرّفات الجهاز للإشعارات",
            text: "معرّف تثبيت Firebase ورمز الإشعارات الخاص بجهازك، ويُستخدمان لإرسال الإشعارات إليك فقط."
          ),
          PolicyBullet(
            label: "بيانات العملاء",
            text: "يعرض لك التطبيق اسم العميل ورقم هاتفه وعنوانه لتوصيل طلبه فقط، ولا يجوز لك استخدامها أو الاحتفاظ بها "
              "لأي غرض آخر."
          ),
          PolicyParagraph(
            "لا يصل التطبيق إلى جهات الاتصال أو الصور أو الكاميرا أو الميكروفون أو الملفات على جهازك، ولا يعرض إعلانات."
          )
        ]
      ),
      PolicySection(
        title: "2. الموقع في الخلفية",
        blocks: <PolicyBlock>[
          PolicyParagraph(
            "يجمع التطبيق موقعك ما دمت مسجلاً الدخول، حتى عندما يعمل في الخلفية أو تكون الشاشة مقفلة أو تستخدم تطبيقاً "
            "آخر كالاتصال بالعميل، ويرسله إلى خوادمنا كل 30 ثانية تقريباً، وذلك من أجل:"
          ),
          PolicyBullet(text: "متابعة إدارة الفرع لسير التوصيلات وموقع كل طيار أثناء العمل."),
          PolicyBullet(text: "إسناد الطلبات الجديدة إلى الطيار المناسب وتقدير وقت وصولها إلى العملاء."),
          PolicyBullet(text: "إرشادك إلى عنوان العميل وحساب المسافة والطريق إليه."),
          PolicyParagraph(
            "يظهر على أندرويد إشعار ثابت طوال مدة مشاركة الموقع، ويظهر على iOS مؤشر الموقع في شريط الحالة. يتوقف جمع "
            "الموقع فور تسجيل الخروج، ويمكنك إلغاء إذن الموقع في أي وقت من إعدادات جهازك، مع العلم أن ذلك يمنع متابعة "
            "توصيلاتك وعرض الطريق إلى العميل. لا نستخدم موقعك للإعلانات ولا نبيعه."
          )
        ]
      ),
      PolicySection(
        title: "3. كيف نستخدم بياناتك",
        blocks: <PolicyBlock>[
          PolicyBullet(text: "تسجيل دخولك والتحقق من هويتك وحماية حسابك."),
          PolicyBullet(text: "إسناد الطلبات إليك وعرض تفاصيلها وإرشادك إلى العملاء."),
          PolicyBullet(text: "إرسال إشعارات الطلبات الجديدة وتحديثاتها إليك."),
          PolicyBullet(text: "حساب المبالغ المحصلة والتسويات وعرض كشف حسابك وتقاريرك."),
          PolicyBullet(text: "تشغيل التطبيق وصيانته وحل مشاكله، والالتزام بالقوانين المعمول بها."),
          PolicyParagraph(
            "لا نبيع بياناتك، ولا نستخدمها للإعلانات أو لتتبعك عبر تطبيقات ومواقع الشركات الأخرى."
          )
        ]
      ),
      PolicySection(
        title: "4. مشاركة البيانات",
        blocks: <PolicyBlock>[
          PolicyBullet(
            label: "جهة عملك",
            text: "يطّلع المطعم أو الفرع الذي تعمل لديه على بيانات حسابك وموقعك وطلباتك وحساباتك لإدارة التوصيل."
          ),
          PolicyBullet(
            label: "Google Firebase وخدمة Apple للإشعارات",
            text: "لإيصال الإشعارات إلى جهازك."
          ),
          PolicyBullet(
            label: "Google Maps Platform",
            text: "لعرض الخريطة وحساب الطريق إلى العميل، ويُرسل إليها موقعك وموقع العميل عند فتح صفحة الطريق."
          ),
          PolicyBullet(
            label: "مزودو استضافة الخوادم",
            text: "لتخزين البيانات ومعالجتها نيابةً عنا."
          ),
          PolicyBullet(
            label: "الجهات المختصة",
            text: "إذا اقتضى القانون أو أمر قضائي ذلك، أو لحماية حقوقنا وسلامة المستخدمين."
          ),
          PolicyParagraph(
            "يلتزم مزودو الخدمات بحماية البيانات وعدم استخدامها إلا لتقديم خدماتهم لنا، وفق سياسات الخصوصية الخاصة بهم، "
            "ومنها سياسة Google على policies.google.com/privacy."
          )
        ]
      ),
      PolicySection(
        title: "5. حماية البيانات",
        blocks: <PolicyBlock>[
          PolicyBullet(text: "تُنقل البيانات بين التطبيق وخوادمنا مشفرة عبر HTTPS."),
          PolicyBullet(
            text: "إذا اخترت «تذكرني» يُحفظ رمز الدخول في التخزين الآمن لجهازك (Keychain على iOS وKeystore على أندرويد)، "
              "ويُحذف عند تسجيل الخروج."
          ),
          PolicyBullet(text: "يقتصر الوصول إلى البيانات على من يحتاج إليها لأداء عمله."),
          PolicyParagraph(
            "لا توجد وسيلة نقل أو تخزين آمنة تماماً، لكننا نتخذ إجراءات معقولة لحماية بياناتك من الوصول أو الاستخدام غير المصرح به."
          )
        ]
      ),
      PolicySection(
        title: "6. الاحتفاظ بالبيانات",
        blocks: <PolicyBlock>[
          PolicyBullet(text: "نحتفظ ببيانات حسابك ما دام حسابك نشطاً."),
          PolicyBullet(
            text: "نحتفظ بسجل المواقع والطلبات المدة اللازمة لتشغيل الخدمة ومراجعة التوصيلات وتسوية الحسابات، ثم نحذفه "
              "أو نجعله مجهول الهوية."
          ),
          PolicyBullet(text: "قد نحتفظ ببعض السجلات المالية مدة أطول إذا ألزمنا القانون بذلك."),
          PolicyBullet(
            text: "عند انتهاء عملك أو طلبك حذف حسابك، نحذف حسابك وبياناتك الشخصية خلال 30 يوماً، عدا ما يلزمنا القانون "
              "بالاحتفاظ به."
          )
        ]
      ),
      PolicySection(
        title: "7. حقوقك وحذف حسابك",
        blocks: <PolicyBlock>[
          PolicyBullet(text: "الاطلاع على بياناتك وطلب نسخة منها."),
          PolicyBullet(text: "تصحيح بياناتك غير الدقيقة."),
          PolicyBullet(text: "طلب حذف حسابك وبياناتك الشخصية."),
          PolicyBullet(text: "سحب موافقتك على الموقع والإشعارات في أي وقت من إعدادات جهازك."),
          PolicyParagraph(
            "لطلب حذف حسابك أو ممارسة أي من هذه الحقوق، راسلنا على البريد الإلكتروني أدناه مع ذكر اسم المستخدم ورقم "
            "هاتفك المسجل، أو تواصل مع إدارة فرعك، وسنرد على طلبك خلال 30 يوماً."
          )
        ]
      ),
      PolicySection(
        title: "8. خصوصية الأطفال",
        blocks: <PolicyBlock>[
          PolicyParagraph(
            "التطبيق مخصص للطيارين البالغين العاملين، وليس موجهاً لمن هم دون 18 عاماً، ولا نجمع عن قصد بيانات الأطفال."
          )
        ]
      ),
      PolicySection(
        title: "9. التغييرات على هذه السياسة",
        blocks: <PolicyBlock>[
          PolicyParagraph(
            "قد نحدّث هذه السياسة من وقت لآخر، وسننشر النسخة المحدثة في التطبيق مع تاريخ آخر تحديث، ونخطرك بأي تغيير جوهري."
          )
        ]
      ),
      PolicySection(
        title: "10. تواصل معنا",
        blocks: <PolicyBlock>[
          PolicyParagraph("لأي سؤال عن هذه السياسة أو عن بياناتك، راسلنا على:"),
          PolicyContactEmail()
        ]
      )
    ]
  );

  static const PrivacyPolicyContent _english = PrivacyPolicyContent(
    lastUpdated: "Last updated: December 7, 2026",
    introduction: "This privacy policy explains how the ${AppBrand.name} app (\"the app\", \"we\") collects, uses, "
      "protects and shares your data. The app is for the delivery riders working for the restaurants and branches we "
      "partner with. Accounts can't be created in the app: the management creates each rider's account. By using the "
      "app, you agree to this policy.",
    sections: <PolicySection>[
      PolicySection(
        title: "1. The data we collect",
        blocks: <PolicyBlock>[
          PolicyBullet(
            label: "Account data",
            text: "Your name, username, phone number, the branch you work with and your photo when there's one, "
              "entered by your employer's management."
          ),
          PolicyBullet(
            label: "Login data",
            text: "Your username and password, sent encrypted to our servers only to verify who you are. "
              "The password isn't saved on your device."
          ),
          PolicyBullet(
            label: "Precise location",
            text: "Your location's coordinates, speed, heading, accuracy and time, for as long as you're logged in, "
              "including while the app runs in the background or the screen is locked. See section 2."
          ),
          PolicyBullet(
            label: "Orders and deliveries",
            text: "The orders assigned to you and their statuses, the reasons for not delivering and the notes you write, "
              "the amounts you collect, the settlements and your account statement."
          ),
          PolicyBullet(
            label: "Device identifiers for notifications",
            text: "Your device's Firebase Installation ID and push token, used only to send you notifications."
          ),
          PolicyBullet(
            label: "Customers' data",
            text: "The app shows you the customer's name, phone number and address only to deliver their order. "
              "You may not use or keep them for any other purpose."
          ),
          PolicyParagraph(
            "The app doesn't access your contacts, photos, camera, microphone or files, and shows no ads."
          )
        ]
      ),
      PolicySection(
        title: "2. Location in the background",
        blocks: <PolicyBlock>[
          PolicyParagraph(
            "The app collects your location for as long as you're logged in, even while it runs in the background, the "
            "screen is locked or you use another app such as calling the customer, and sends it to our servers about "
            "every 30 seconds, to:"
          ),
          PolicyBullet(text: "Let the branch's management follow the deliveries and where each rider is while working."),
          PolicyBullet(text: "Assign new orders to the right rider and estimate when they reach the customers."),
          PolicyBullet(text: "Guide you to the customer's address, with the distance and the route."),
          PolicyParagraph(
            "On Android, a notification stays shown while your location is shared; on iOS, the location indicator shows "
            "in the status bar. The collection stops as soon as you log out, and you can revoke the location permission "
            "at any time in your device's settings, which stops following your deliveries and showing the route to the "
            "customer. We don't use your location for ads, nor sell it."
          )
        ]
      ),
      PolicySection(
        title: "3. How we use your data",
        blocks: <PolicyBlock>[
          PolicyBullet(text: "Logging you in, verifying who you are and protecting your account."),
          PolicyBullet(text: "Assigning orders to you, showing their details and guiding you to the customers."),
          PolicyBullet(text: "Notifying you of new orders and their updates."),
          PolicyBullet(text: "Calculating the collected amounts and settlements, and showing your statement and reports."),
          PolicyBullet(text: "Running, maintaining and fixing the app, and complying with the applicable laws."),
          PolicyParagraph(
            "We don't sell your data, nor use it for ads or to track you across other companies' apps and websites."
          )
        ]
      ),
      PolicySection(
        title: "4. Sharing your data",
        blocks: <PolicyBlock>[
          PolicyBullet(
            label: "Your employer",
            text: "The restaurant or branch you work for sees your account, location, orders and statement "
              "to manage the deliveries."
          ),
          PolicyBullet(
            label: "Google Firebase and the Apple Push Notification service",
            text: "To deliver the notifications to your device."
          ),
          PolicyBullet(
            label: "Google Maps Platform",
            text: "To show the map and find the route to the customer; your location and the customer's are sent to it "
              "when you open the route."
          ),
          PolicyBullet(
            label: "Server hosting providers",
            text: "To store and process the data on our behalf."
          ),
          PolicyBullet(
            label: "Authorities",
            text: "When the law or a court order requires it, or to protect our rights and the users' safety."
          ),
          PolicyParagraph(
            "The service providers are bound to protect the data and use it only to provide their services to us, under "
            "their own privacy policies, such as Google's at policies.google.com/privacy."
          )
        ]
      ),
      PolicySection(
        title: "5. Protecting your data",
        blocks: <PolicyBlock>[
          PolicyBullet(text: "The data travels encrypted between the app and our servers, over HTTPS."),
          PolicyBullet(
            text: "When you choose \"Remember me\", your login token is kept in your device's secure storage "
              "(the Keychain on iOS, the Keystore on Android), and deleted when you log out."
          ),
          PolicyBullet(text: "Access to the data is limited to those who need it for their work."),
          PolicyParagraph(
            "No transmission or storage is completely secure, but we take reasonable measures to protect your data from "
            "unauthorized access or use."
          )
        ]
      ),
      PolicySection(
        title: "6. Keeping your data",
        blocks: <PolicyBlock>[
          PolicyBullet(text: "We keep your account's data while your account is active."),
          PolicyBullet(
            text: "We keep the locations and orders history for as long as needed to run the service, review the "
              "deliveries and settle the accounts, then delete or anonymize it."
          ),
          PolicyBullet(text: "Some financial records may be kept longer when the law requires it."),
          PolicyBullet(
            text: "When your work ends or you ask to delete your account, we delete your account and personal data "
              "within 30 days, except what the law requires us to keep."
          )
        ]
      ),
      PolicySection(
        title: "7. Your rights and deleting your account",
        blocks: <PolicyBlock>[
          PolicyBullet(text: "Access your data and get a copy of it."),
          PolicyBullet(text: "Correct your inaccurate data."),
          PolicyBullet(text: "Ask for your account and personal data to be deleted."),
          PolicyBullet(text: "Withdraw your consent to the location and notifications at any time in your device's settings."),
          PolicyParagraph(
            "To delete your account or exercise any of these rights, email us at the address below with your username "
            "and registered phone number, or contact your branch's management. We'll answer within 30 days."
          )
        ]
      ),
      PolicySection(
        title: "8. Children's privacy",
        blocks: <PolicyBlock>[
          PolicyParagraph(
            "The app is for working adult riders, not for anyone under 18, and we don't knowingly collect children's data."
          )
        ]
      ),
      PolicySection(
        title: "9. Changes to this policy",
        blocks: <PolicyBlock>[
          PolicyParagraph(
            "We may update this policy from time to time. We'll publish the updated version in the app with its date, "
            "and notify you of any significant change."
          )
        ]
      ),
      PolicySection(
        title: "10. Contact us",
        blocks: <PolicyBlock>[
          PolicyParagraph("For any question about this policy or your data, email us at:"),
          PolicyContactEmail()
        ]
      )
    ]
  );
}

final class const PolicySection({required final String title, required final List<PolicyBlock> blocks});

sealed class const PolicyBlock();

final class const PolicyParagraph(final String text) extends PolicyBlock;

final class const PolicyBullet({
  required final String text,
  /// What the bullet is about, shown bold before the [text].
  final String? label
}) extends PolicyBlock;

/// [AppBrand.supportEmail], which opens the mail app.
final class const PolicyContactEmail() extends PolicyBlock;
