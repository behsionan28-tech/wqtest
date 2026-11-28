//
//  main.m —— App Group 能力测试（20 行核心逻辑）
//  打开 App 直接显示结果，不用连 Xcode
//
#import <UIKit/UIKit.h>
#import "wq_nogroup.h"

@interface T : UIViewController
@property (nonatomic, strong) UITextView *tv;
@end

@implementation T
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor blackColor];

    self.tv = [[UITextView alloc] initWithFrame:self.view.bounds];
    self.tv.backgroundColor = [UIColor blackColor];
    self.tv.textColor = [UIColor colorWithRed:0.2 green:1 blue:0.4 alpha:1];
    self.tv.font = [UIFont fontWithName:@"Menlo" size:12];
    self.tv.editable = NO;
    self.tv.textContainerInset = UIEdgeInsetsMake(60, 16, 60, 16);
    [self.view addSubview:self.tv];

    [self run];
}

- (void)log:(NSString *)s {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.tv.text = [self.tv.text stringByAppendingFormat:@"%@\n", s];
        NSLog(@"[test] %@", s);
    });
}

- (void)run {
    NSMutableString *r = [NSMutableString string];

    [r appendString:@"=== 环境 ===\n"];
    UIDevice *d = [UIDevice currentDevice];
    [r appendFormat:@"系统: %@ %@\n", d.systemName, d.systemVersion];
    [r appendFormat:@"机型: %@\n", d.model];

    // ① App Group 测试（免费签名会 MISSING）
    [r appendString:@"\n=== ① App Group ===\n"];
    NSString *g = @"group.com.example.wqapp";
    NSURL *u = [[NSFileManager defaultManager]
                containerURLForSecurityApplicationGroupIdentifier:g];
    [r appendFormat:@"%@: %@\n", g, u ? @"✅ 有权限" : @"❌ 无权限"];
    if (u) [r appendFormat:@"路径: %@\n", u.path];

    // ② class 13 路线（不需要 App Group）
    [r appendString:@"\n=== ② class 13 路线 ===\n"];
    int r1 = wq_nogroup_selftest();
    if (r1 == 0) {
        [r appendString:@"✅ class 13 可用！\n"];
        [r appendString:@"（免费签名也能跑）\n"];
    } else {
        [r appendFormat:@"❌ class 13 不可用（错误码 %d）\n", r1];
        [r appendString:@"  1=dlopen失败 2=函数缺失\n"];
        [r appendString:@"  3=query创建失败 6=被沙箱拒\n"];
        [r appendString:@"  7=内核拒签 8=consume失败\n"];
    }

    // ③ 能不能读到系统文件
    [r appendString:@"\n=== ③ 文件访问 ===\n"];
    int64_t h = wq_nogroup("/var/mobile/Containers/Data/Application", false);
    if (h >= 0) {
        [r appendString:@"✅ 拿到容器根 token\n"];
        NSArray *a = [[NSFileManager defaultManager]
                      contentsOfDirectoryAtPath:@"/var/mobile/Containers/Data/Application"
                      error:nil];
        [r appendFormat:@"   枚举到 %lu 个容器\n", (unsigned long)a.count];
        if (a.count > 0) {
            [r appendString:@"   前 3 个:\n"];
            for (NSInteger i = 0; i < MIN(3, a.count); i++)
                [r appendFormat:@"     %@\n", a[i]];
        }
        wq_nogroup_release(h);
    } else {
        [r appendFormat:@"❌ 拿不到（错误码 %lld）\n", (long long)h];
    }

    // ④ 结论
    [r appendString:@"\n=== 结论 ===\n"];
    if (r1 == 0) {
        [r appendString:@"这个证书可用（class 13 路线）\n"];
        [r appendString:@"可以用免费 Apple ID 签名\n"];
    } else if (u) {
        [r appendString:@"class 13 不行，但有 App Group\n"];
        [r appendString:@"用 App Group 路线也能跑\n"];
    } else {
        [r appendString:@"两条路都不行\n"];
        [r appendString:@"这个证书没用，换一个\n"];
    }

    dispatch_async(dispatch_get_main_queue(), ^{
        self.tv.text = r;
        NSLog(@"[test] %@", r);
    });
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([T class]));
    }
}
