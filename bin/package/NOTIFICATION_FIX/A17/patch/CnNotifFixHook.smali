.class public final Lcom/miui/server/notiffix/CnNotifFixHook;
.super Ljava/lang/Object;
.source "CnNotifFixHook.java"


# static fields
.field private static final ACTION_C2DM_RECEIVE:Ljava/lang/String; = "com.google.android.c2dm.intent.RECEIVE"

.field private static final MAX_CACHE_SIZE:I = 0x200

.field public static final PROP_BYPASS_BG:Ljava/lang/String; = "persist.sys.notiffix.bypass_bg"

.field public static final PROP_ENABLE:Ljava/lang/String; = "persist.sys.notiffix.enable"

.field public static final PROP_KEEP_GMS:Ljava/lang/String; = "persist.sys.notiffix.keep_gms"

.field public static final PROP_SWIPE_PROTECT:Ljava/lang/String; = "persist.sys.notiffix.swipe_protect"

.field private static final sPushCache:Ljava/util/concurrent/ConcurrentHashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/ConcurrentHashMap<",
            "Ljava/lang/String;",
            "Ljava/lang/Boolean;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 24
    new-instance v0, Ljava/util/concurrent/ConcurrentHashMap;

    invoke-direct {v0}, Ljava/util/concurrent/ConcurrentHashMap;-><init>()V

    sput-object v0, Lcom/miui/server/notiffix/CnNotifFixHook;->sPushCache:Ljava/util/concurrent/ConcurrentHashMap;

    return-void
.end method

.method private constructor <init>()V
    .locals 0

    .line 26
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 27
    return-void
.end method

.method public static bypassBg()Z
    .locals 2

    .line 38
    invoke-static {}, Lcom/miui/server/notiffix/CnNotifFixHook;->isEnabled()Z

    move-result v0

    if-eqz v0, :cond_0

    const-string v0, "persist.sys.notiffix.bypass_bg"

    const/4 v1, 0x1

    invoke-static {v0, v1}, Landroid/os/SystemProperties;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 v1, 0x0

    :goto_0
    return v1
.end method

.method public static isEnabled()Z
    .locals 2

    .line 30
    const-string v0, "persist.sys.notiffix.enable"

    const/4 v1, 0x1

    invoke-static {v0, v1}, Landroid/os/SystemProperties;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    return v0
.end method

.method public static isProtectedGmsPackage(Ljava/lang/String;)Z
    .locals 2

    .line 65
    invoke-static {}, Lcom/miui/server/notiffix/CnNotifFixHook;->keepGms()Z

    move-result v0

    const/4 v1, 0x0

    if-eqz v0, :cond_3

    if-nez p0, :cond_0

    goto :goto_0

    .line 68
    :cond_0
    const-string v0, "com.google.android.gms"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1

    .line 69
    const-string v0, "com.google.android.gsf"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1

    .line 70
    const-string v0, "com.android.vending"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1

    .line 71
    const-string v0, ".gms"

    invoke-virtual {p0, v0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p0

    if-eqz p0, :cond_2

    :cond_1
    const/4 v1, 0x1

    .line 68
    :cond_2
    return v1

    .line 66
    :cond_3
    :goto_0
    return v1
.end method

.method public static isPushCapablePackage(Landroid/content/Context;Ljava/lang/String;)Z
    .locals 4

    .line 75
    const/4 v0, 0x0

    if-eqz p1, :cond_7

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_0

    goto/16 :goto_1

    .line 78
    :cond_0
    const-string v1, "com.google.android.gms"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const/4 v2, 0x1

    if-nez v1, :cond_6

    .line 79
    const-string v1, "com.google.android.gsf"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_6

    .line 80
    const-string v1, "com.android.vending"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_6

    .line 81
    const-string v1, "com.xiaomi.xmsf"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    goto :goto_0

    .line 84
    :cond_1
    sget-object v1, Lcom/miui/server/notiffix/CnNotifFixHook;->sPushCache:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v1, p1}, Ljava/util/concurrent/ConcurrentHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Boolean;

    .line 85
    if-eqz v1, :cond_2

    .line 86
    invoke-virtual {v1}, Ljava/lang/Boolean;->booleanValue()Z

    move-result p0

    return p0

    .line 88
    :cond_2
    if-nez p0, :cond_3

    .line 89
    return v0

    .line 91
    :cond_3
    nop

    .line 93
    :try_start_0
    invoke-virtual {p0}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object p0

    .line 94
    if-eqz p0, :cond_4

    .line 95
    new-instance v1, Landroid/content/Intent;

    const-string v3, "com.google.android.c2dm.intent.RECEIVE"

    invoke-direct {v1, v3}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    .line 96
    invoke-virtual {v1, p1}, Landroid/content/Intent;->setPackage(Ljava/lang/String;)Landroid/content/Intent;

    .line 97
    nop

    .line 100
    const v3, 0xc0200

    invoke-virtual {p0, v1, v3}, Landroid/content/pm/PackageManager;->queryBroadcastReceivers(Landroid/content/Intent;I)Ljava/util/List;

    move-result-object p0

    .line 101
    if-eqz p0, :cond_4

    invoke-interface {p0}, Ljava/util/List;->isEmpty()Z

    move-result p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-nez p0, :cond_4

    .line 102
    move v0, v2

    .line 107
    :cond_4
    nop

    .line 108
    sget-object p0, Lcom/miui/server/notiffix/CnNotifFixHook;->sPushCache:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {p0}, Ljava/util/concurrent/ConcurrentHashMap;->size()I

    move-result p0

    const/16 v1, 0x200

    if-lt p0, v1, :cond_5

    .line 109
    sget-object p0, Lcom/miui/server/notiffix/CnNotifFixHook;->sPushCache:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {p0}, Ljava/util/concurrent/ConcurrentHashMap;->clear()V

    .line 111
    :cond_5
    sget-object p0, Lcom/miui/server/notiffix/CnNotifFixHook;->sPushCache:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v1

    invoke-virtual {p0, p1, v1}, Ljava/util/concurrent/ConcurrentHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 112
    return v0

    .line 105
    :catchall_0
    move-exception p0

    .line 106
    return v0

    .line 82
    :cond_6
    :goto_0
    return v2

    .line 76
    :cond_7
    :goto_1
    return v0
.end method

.method public static keepGms()Z
    .locals 2

    .line 34
    invoke-static {}, Lcom/miui/server/notiffix/CnNotifFixHook;->isEnabled()Z

    move-result v0

    if-eqz v0, :cond_0

    const-string v0, "persist.sys.notiffix.keep_gms"

    const/4 v1, 0x1

    invoke-static {v0, v1}, Landroid/os/SystemProperties;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 v1, 0x0

    :goto_0
    return v1
.end method

.method public static protectSwipe()Z
    .locals 2

    .line 42
    invoke-static {}, Lcom/miui/server/notiffix/CnNotifFixHook;->isEnabled()Z

    move-result v0

    if-eqz v0, :cond_0

    const-string v0, "persist.sys.notiffix.swipe_protect"

    const/4 v1, 0x1

    invoke-static {v0, v1}, Landroid/os/SystemProperties;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 v1, 0x0

    :goto_0
    return v1
.end method

.method public static resolveCnModel(Z)Z
    .locals 1

    .line 51
    invoke-static {}, Lcom/miui/server/notiffix/CnNotifFixHook;->bypassBg()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 52
    const/4 p0, 0x0

    return p0

    .line 54
    :cond_0
    return p0
.end method

.method public static resolveSetCnModel(Z)Z
    .locals 1

    .line 58
    invoke-static {}, Lcom/miui/server/notiffix/CnNotifFixHook;->bypassBg()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 59
    const/4 p0, 0x0

    return p0

    .line 61
    :cond_0
    return p0
.end method

.method public static shouldAllowStartOrRestart(Landroid/content/Context;Ljava/lang/String;)Z
    .locals 1

    .line 116
    invoke-static {}, Lcom/miui/server/notiffix/CnNotifFixHook;->bypassBg()Z

    move-result v0

    if-nez v0, :cond_0

    .line 117
    const/4 p0, 0x0

    return p0

    .line 119
    :cond_0
    invoke-static {p0, p1}, Lcom/miui/server/notiffix/CnNotifFixHook;->isPushCapablePackage(Landroid/content/Context;Ljava/lang/String;)Z

    move-result p0

    return p0
.end method

.method public static shouldProtectOnSwipe(Landroid/content/Context;Ljava/lang/String;)Z
    .locals 1

    .line 123
    invoke-static {}, Lcom/miui/server/notiffix/CnNotifFixHook;->protectSwipe()Z

    move-result v0

    if-nez v0, :cond_0

    .line 124
    const/4 p0, 0x0

    return p0

    .line 126
    :cond_0
    invoke-static {p0, p1}, Lcom/miui/server/notiffix/CnNotifFixHook;->isPushCapablePackage(Landroid/content/Context;Ljava/lang/String;)Z

    move-result p0

    return p0
.end method
