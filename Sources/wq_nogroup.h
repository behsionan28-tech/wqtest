//
//  wq_nogroup.h
//  不需要 App Group 的版本（用 bad_query 的 class 13 路线）
//
//  原理：
//    class 7  = 自己的 App Group（需要 entitlement）
//    class 13 = MobileGestalt 的 SystemGroup（系统内置，不需要 entitlement）
//
//  如果 class 13 路线可用，免费 Apple ID 签名也能跑
//
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 返回值同 worse_query
/// -1 = dlopen 失败 / 函数缺失（iOS 版本不支持）
/// -2 = query 创建失败
/// -3 = query 被拒（被沙箱挡住）
/// -4 = 内核拒绝签发 token
/// -5 = asprintf 失败
/// -254 = 目标不存在
/// >=0 = 成功（sandbox extension handle）
int64_t wq_nogroup(const char *path, bool create);

/// 释放
void wq_nogroup_release(int64_t handle);

/// 自检：能不能用 class 13
/// 返回 0 = 可用，其他 = 失败原因
int wq_nogroup_selftest(void);

NS_ASSUME_NONNULL_END
