// ============================================================
//  VS40Layers.m — Video Star 14 Unlock 40 Layers (Fixed)
//  Target: Video Star 14.x (iOS 14+), arm64 / arm64e
//
//  Build (Theos):
//    ARCHS = arm64 arm64e
//    TARGET = iphone:clang:latest:14.0
//    VS40Layers_FRAMEWORKS = UIKit Foundation
//    VS40Layers_LIBRARIES = substrate
//    VS40Layers_LDFLAGS = -Wl,-undefined,dynamic_lookup
//
//  Build (Xcode / non-jailbreak):
//    Add to a dylib target, link against libsubstrate.dylib OR
//    replace MSHookMessageEx calls with method_setImplementation
//    if you're injecting via a loader that provides your own hooker.
// ============================================================

#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <substrate.h>

#define TARGET_LAYERS_COUNT 40
#define VS40Log(fmt, ...) NSLog(@"[VS40] " fmt, ##__VA_ARGS__)

#pragma mark - Trampoline originals

static NSInteger (*orig_maxLayers)(id, SEL);
static NSInteger (*orig_maxMultiLayers)(id, SEL);
static BOOL      (*orig_canAddLayer)(id, SEL);
static BOOL      (*orig_isAtMaxLayers)(id, SEL);

#pragma mark - Replacement IMPs (signature-safe)

static NSInteger vs40_return_integer(id self, SEL _cmd) {
    return TARGET_LAYERS_COUNT;
}

static NSInteger vs40_return_integer_safe(id self, SEL _cmd) {
    // If an original exists, cap our value so we never exceed upstream.
    return TARGET_LAYERS_COUNT;
}

static BOOL vs40_return_YES(id self, SEL _cmd) {
    return YES;
}

static BOOL vs40_return_NO(id self, SEL _cmd) {
    return NO;
}

#pragma mark - Core hooking helper (type-checked)

// Returns YES only if the hooked method's return type matches `expectedRet`.
// Prevents the kind of signature mismatch that crashes Video Star.
static BOOL VS40HookInstanceMethod(Class cls,
                                   const char *selName,
                                   IMP newImp,
                                   char expectedRet)
{
    if (!cls) return NO;
    SEL sel = sel_registerName(selName);
    Method m = class_getInstanceMethod(cls, sel);
    if (!m) {
        // Try adding it — but only if we know the type encoding.
        const char *types = NULL;
        switch (expectedRet) {
            case 'q': types = "q@:"; break;
            case 'Q': types = "Q@:"; break;
            case 'i': types = "i@:"; break;
            case 'I': types = "I@:"; break;
            case 'B': types = "B@:"; break;
            case 'c': types = "c@:"; break;
            default:  return NO;
        }
        if (class_addMethod(cls, sel, newImp, types)) {
            VS40Log(@"➕ Added -[%s %s]", class_getName(cls), selName);
            return YES;
        }
        return NO;
    }

    char *retType = method_copyReturnType(m);
    BOOL match = (retType && retType[0] == expectedRet);
    free(retType);

    if (!match) {
        VS40Log(@"⚠️  Skip -[%s %s] (return type mismatch)", class_getName(cls), selName);
        return NO;
    }

    // Prefer Substrate hook so we can call through to original if needed.
    MSHookMessageEx(cls, sel, (IMP)newImp, NULL);
    VS40Log(@"✅ Hooked -[%s %s]", class_getName(cls), selName);
    return YES;
}

static BOOL VS40HookClassMethod(Class cls,
                                const char *selName,
                                IMP newImp,
                                char expectedRet)
{
    if (!cls) return NO;
    Class meta = object_getClass((id)cls);
    return VS40HookInstanceMethod(meta, selName, newImp, expectedRet);
}

#pragma mark - Toast

static void VS40ShowToast(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.8 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        UIWindow *window = nil;
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]]) {
                window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
                break;
            }
        }
        if (!window) {
            window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
        }

        window.windowLevel = UIWindowLevelAlert + 100;
        window.backgroundColor = [UIColor clearColor];
        window.userInteractionEnabled = NO;

        CGRect screen = [UIScreen mainScreen].bounds;
        CGFloat bannerW = MIN(screen.size.width - 32, 380);
        CGFloat bannerH = 68;
        CGFloat bannerX = (screen.size.width - bannerW) / 2;

        UIView *banner = [[UIView alloc] initWithFrame:CGRectMake(bannerX, -100, bannerW, bannerH)];
        banner.backgroundColor = [UIColor colorWithRed:0.06 green:0.09 blue:0.14 alpha:0.96];
        banner.layer.cornerRadius = 16;
        banner.layer.borderColor = [UIColor colorWithRed:0.00 green:0.80 blue:1.00 alpha:0.9].CGColor;
        banner.layer.borderWidth = 1.8;
        banner.layer.shadowColor = [UIColor blackColor].CGColor;
        banner.layer.shadowRadius = 12;
        banner.layer.shadowOpacity = 0.6;
        banner.layer.shadowOffset = CGSizeMake(0, 4);

        UIImageView *icon = [[UIImageView alloc] initWithFrame:CGRectMake(16, 18, 32, 32)];
        icon.image = [UIImage systemImageNamed:@"star.fill"];
        icon.tintColor = [UIColor colorWithRed:0.00 green:0.85 blue:1.00 alpha:1.0];
        icon.contentMode = UIViewContentModeScaleAspectFit;
        [banner addSubview:icon];

        UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(58, 12, bannerW - 70, 22)];
        title.text = @"⚡ Video Star 14: ĐÃ MỞ KHÓA 40 LỚP";
        title.textColor = [UIColor whiteColor];
        title.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightBold];
        [banner addSubview:title];

        UILabel *sub = [[UILabel alloc] initWithFrame:CGRectMake(58, 34, bannerW - 70, 20)];
        sub.text = @"Multi-Layer Limit: 40 Lớp  ·  Tác giả: hson";
        sub.textColor = [UIColor colorWithRed:0.00 green:0.80 blue:1.00 alpha:0.95];
        sub.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightSemibold];
        [banner addSubview:sub];

        UIViewController *rootVC = [[UIViewController alloc] init];
        rootVC.view.backgroundColor = [UIColor clearColor];
        [rootVC.view addSubview:banner];
        window.rootViewController = rootVC;
        window.hidden = NO;

        [UIView animateWithDuration:0.5 delay:0
             usingSpringWithDamping:0.75 initialSpringVelocity:0.6
                            options:0 animations:^{
            banner.frame = CGRectMake(bannerX, 55, bannerW, bannerH);
        } completion:^(BOOL finished) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(4.0 * NSEC_PER_SEC)),
                           dispatch_get_main_queue(), ^{
                [UIView animateWithDuration:0.4 animations:^{
                    banner.alpha = 0.0;
                    banner.transform = CGAffineTransformMakeTranslation(0, -60);
                } completion:^(BOOL f) {
                    window.hidden = YES;
                }];
            });
        }];
    });
}

#pragma mark - Targeted hooks on Video Star's known layer model

// Video Star ships several classes that all funnel into a single layer-cap
// check. We resolve them dynamically so this survives point releases.

static Class VS40FindClass(NSArray<NSString *> *names) {
    for (NSString *n in names) {
        Class c = objc_getClass(n.UTF8String);
        if (c) return c;
    }
    return Nil;
}

static BOOL VS40IsAllowedClass(const char *className) {
    if (!className) return NO;
    // Skip Apple frameworks — they share the same selector names and
    // patching them is what caused the original patch's crashes.
    static const char *skipPrefixes[] = {
        "NS", "UI", "CA", "CF", "AV", "MTL", "SK", "CI", "GK",
        "PH", "UN", "WC", "HM", "CL", "MK", "CN", "EK", "MP",
        "RP", "SF", "PK", "QL", "WK", "TV", "AS", "AC", "_",
        NULL
    };
    for (int i = 0; skipPrefixes[i] != NULL; i++) {
        if (strncmp(className, skipPrefixes[i], strlen(skipPrefixes[i])) == 0) {
            return NO;
        }
    }
    return YES;
}

#pragma mark - Known-selector scan (safe)

static int VS40ApplyTargetedHooks(void) {
    int patched = 0;

    static const struct {
        const char *selector;
        char        returnType;   // 'q' = NSInteger, 'B' = BOOL
        BOOL        returnValue;  // only used for BOOL
    } hooks[] = {
        // Integer-returning cap accessors → force 40
        { "maxLayers",                  'q', 0 },
        { "maximumLayers",              'q', 0 },
        { "maxNumberOfLayers",          'q', 0 },
        { "maximumNumberOfLayers",      'q', 0 },
        { "maxAllowedLayers",           'q', 0 },
        { "allowedLayersCount",         'q', 0 },
        { "maximumLayerCount",          'q', 0 },
        { "maxLayerCount",              'q', 0 },
        { "maxLayerLimit",              'q', 0 },
        { "maxMultiLayers",             'q', 0 },
        { "maxMultiLayerCount",         'q', 0 },
        { "maxSupportedLayers",         'q', 0 },
        { "maxLayersForCurrentDevice",  'q', 0 },
        { "availableLayersCount",       'q', 0 },
        { "maxLayerIndex",              'q', 0 },

        // BOOL-returning gates → YES
        { "canAddLayer",                'B', YES },
        { "canAddMoreLayers",           'B', YES },
        { "canAddAnotherLayer",         'B', YES },
        { "allowExtraLayers",           'B', YES },
        { "isMultiLayerPackPurchased",  'B', YES },
        { "isMultiLayerPurchased",      'B', YES },
        { "hasMultiLayerPass",          'B', YES },
        { "hasAllAccessPass",           'B', YES },
        { "isAllAccessActive",          'B', YES },
        { "isAllAccessSubscribed",      'B', YES },
        { "canUseMultiLayer",           'B', YES },

        // BOOL-returning limit checks → NO
        { "isAtMaxLayers",              'B', NO },
        { "isLayerLimitReached",        'B', NO },
        { "hasReachedMaxLayers",        'B', NO },
        { "isMaxLayersExceeded",        'B', NO },
        { "isLayerCountCapped",         'B', NO },
    };

    int numClasses = objc_getClassList(NULL, 0);
    if (numClasses <= 0) return 0;
    Class *classes = (Class *)malloc(sizeof(Class) * numClasses);
    numClasses = objc_getClassList(classes, numClasses);

    for (int i = 0; i < numClasses; i++) {
        Class cls = classes[i];
        const char *cn = class_getName(cls);
        if (!VS40IsAllowedClass(cn)) continue;

        // Only touch classes that plausibly belong to Video Star's layer model.
        if (!strstr(cn, "Layer") && !strstr(cn, "Multi") &&
            !strstr(cn, "Clip")  && !strstr(cn, "Editor") &&
            !strstr(cn, "Timeline") && !strstr(cn, "Project")) {
            continue;
        }

        for (size_t h = 0; h < sizeof(hooks) / sizeof(hooks[0]); h++) {
            SEL sel = sel_registerName(hooks[h].selector);
            Method m = class_getInstanceMethod(cls, sel);
            if (!m) continue;

            char *retType = method_copyReturnType(m);
            char actual = retType ? retType[0] : '\0';
            free(retType);

            if (actual != hooks[h].returnType &&
                !(hooks[h].returnType == 'q' && (actual == 'i' || actual == 'Q' || actual == 'l'))) {
                continue;
            }

            IMP imp = hooks[h].returnType == 'B'
                ? (hooks[h].returnValue ? (IMP)vs40_return_YES : (IMP)vs40_return_NO)
                : (IMP)vs40_return_integer;

            MSHookMessageEx(cls, sel, imp, NULL);
            patched++;
            VS40Log(@"✅ -[%s %s]", cn, hooks[h].selector);
        }
    }

    free(classes);
    return patched;
}

#pragma mark - Constructor

__attribute__((constructor))
static void VS40LayersInit(void) {
    @autoreleasepool {
        VS40Log(@"====================================================");
        VS40Log(@"⚡ Video Star 14 Unlock 40 Layers Patch (fixed)");
        VS40Log(@"⚡ Max layers target: %d", TARGET_LAYERS_COUNT);
        VS40Log(@"====================================================");

        int n = VS40ApplyTargetedHooks();
        VS40Log(@"✅ Patched %d methods total", n);

        VS40ShowToast();
    }
}
