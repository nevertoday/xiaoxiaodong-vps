// R4S 方案硬件设备推荐的唯一数据来源：
// - 完整页（/howto/hardware/、/en/howto/hardware/）和各教程里的精简入口（HardwareList.astro）都读这里。
// - 后续新增或补充推荐链接：给对应条目的 url 填上网址，再填 cta / en.cta，中英文页会自动出现购买按钮；
//   新增宽带档位或配件，直接往 HARDWARE_ROUTERS 或 HARDWARE_ACCESSORIES 数组里加一条即可。

export const HARDWARE_ROUTERS = [
  {
    id: "r4s-gigabit",
    icon: "Network",
    recommended: true,
    url: "https://m.tb.cn/h.Q0xdUxZ",
    tier: "千兆及以下宽带",
    badge: "当前主力推荐",
    name: "NanoPi R4S",
    summary:
      "家里是千兆（1000M 及以下）宽带，或者出差带去酒店插网线，直接买这台。本教程提供的系统包（Kwrt 25.12.7）和默认设置包（R4S-setup.tar.gz）就是专门给它配好的，写进卡里插上就能用。",
    points: [
      "机身自带一进一出两个千兆网线口（WAN 进网 + LAN 出网），家用千兆宽带和酒店网口都够用",
      "巴掌大小，塞进双肩包出差几乎不占地方",
      "下单时核对型号是 NanoPi R4S，建议选带外壳和电源的套装，省得自己另配（具体版本、价格和库存以店铺页面为准）",
    ],
    cta: "去淘宝看 NanoPi R4S",
    storeNote: "",
    en: {
      tier: "Up to 1 Gbps internet",
      badge: "Recommended",
      name: "NanoPi R4S",
      summary:
        "Pick this for home internet up to 1 Gbps or hotel rooms with wired Ethernet. The system image (Kwrt 25.12.7) and ready-made settings (R4S-setup.tar.gz) in this guide are built specifically for the NanoPi R4S.",
      points: [
        "Two gigabit Ethernet ports (WAN in + LAN out) — handles gigabit home lines and hotel Ethernet easily",
        "Palm-sized box that packs effortlessly for work trips",
        "Confirm the exact model is NanoPi R4S and choose a bundle with case and power supply so you don’t need extras (specs, prices and stock as shown on the store page)",
      ],
      cta: "View NanoPi R4S on Taobao",
      storeNote:
        "This link opens Taobao (mainland China). Outside China, search for FriendlyElec NanoPi R4S from the official store or local distributors.",
    },
  },
  {
    id: "router-multi-gig",
    icon: "Gauge",
    recommended: false,
    url: null, // 后续选定超千兆机型后填入购买链接即可启用按钮
    tier: "超过千兆宽带（如 2000M / 2.5G）",
    badge: "待补充链接",
    name: "超千兆软路由方案",
    summary:
      "留给家里拉了 2000M 等超千兆宽带、想跑满 2.5G 网速的用户。注意：本教程目前提供的系统包和设置包只给 NanoPi R4S 用，不能刷到别的机器上。",
    points: [
      "如果是日常出差用，或者家里在千兆及以内，直接买上面的 NanoPi R4S 最省心",
      "等我们测好超千兆（2.5G）机型和对应的懒人固件后，会直接在这里补上型号和链接",
    ],
    cta: "",
    storeNote: "",
    en: {
      tier: "Faster than 1 Gbps (2.5G+)",
      badge: "Coming soon",
      name: "Multi-gigabit router option",
      summary:
        "Reserved for home lines faster than 1 Gbps (such as 2 Gbps) if you want full 2.5G speed. Note: our current system image and preset only work on the NanoPi R4S and cannot be flashed onto other models.",
      points: [
        "For work travel or home connections up to 1 Gbps, the NanoPi R4S above is the easiest choice",
        "Tested 2.5G models and matching ready-made firmware links will be added right here once ready",
      ],
      cta: "",
      storeNote: "",
    },
  },
];

export const HARDWARE_ACCESSORIES = [
  {
    id: "wifi-router",
    icon: "Wifi",
    url: null, // 后续有推荐的便携无线路由器链接，直接填在这里
    badge: "必选 · 闲置可复用",
    name: "普通无线路由器（带 WAN 进网口）",
    summary:
      "R4S 自己不会发 Wi-Fi，这台无线路由器就接在 R4S 后面，专门给手机和电脑发 Wi-Fi。家里要是有吃灰的旧路由器，直接拿来用就行，不用新买。",
    points: [
      "背面带一个独立的 WAN 口（有时标成 Internet，通常颜色跟其他口不同），支持常见的「自动获取 IP（动态 IP / DHCP）」就行",
      "经常带出门出差的话，优先选小巧轻便、支持 5 GHz 双频的便携路由器",
      "接在 R4S 后面用普通路由模式就能直接上手，不用急着研究 AP 模式",
    ],
    cta: "",
    en: {
      badge: "Required · reuse if owned",
      name: "Regular Wi-Fi router (with a WAN port)",
      summary:
        "The R4S has no built-in Wi-Fi, so this router plugs in behind it to create Wi-Fi for your phone and laptop. Any spare router lying around at home works — no need to buy a new one.",
      points: [
        "Just needs a dedicated WAN (or Internet) port and standard Automatic IP (Dynamic IP / DHCP) support",
        "If you travel often, pick a compact, lightweight dual-band (5 GHz) travel router",
        "Standard router mode works right out of the box behind the R4S; AP mode is optional",
      ],
      cta: "",
    },
  },
  {
    id: "tf-card-reader",
    icon: "HardDrive",
    url: null, // 后续有推荐的 TF 卡 / 读卡器链接，直接填在这里
    badge: "必选",
    name: "小内存卡（TF / microSD 卡）和读卡器",
    summary:
      "就是手机、行车记录仪常用的那种小卡。用来装 R4S 的系统（R4S.img），写好后插在 R4S 里面一直用。选一张里面资料可以清空的卡。",
    points: [
      "买大牌正规店的小内存卡就行，16 GB–64 GB 绰绰有余（教程用闪迪 SanDisk 32 GB 演示）",
      "别图便宜买杂牌卡，很容易在写卡检查时报错，或者用没多久就损坏",
      "电脑如果没有自带插卡槽，顺手配一个普通 USB 读卡器；有卡槽就不用买",
    ],
    cta: "",
    en: {
      badge: "Required",
      name: "microSD (TF) card and card reader",
      summary:
        "The tiny memory card used in cameras and dashcams. It holds the R4S system (R4S.img) and stays inside the R4S while running. Use a card whose files can be erased.",
      points: [
        "Any reliable brand card between 16 GB and 64 GB is plenty (this guide demonstrates with a 32 GB SanDisk card)",
        "Skip cheap unbranded cards — they often fail verification during flashing or die early",
        "Add a basic USB card reader if your computer doesn’t have a built-in card slot",
      ],
      cta: "",
    },
  },
  {
    id: "cables-power-nic",
    icon: "Plug",
    url: null, // 后续有推荐的网线 / USB 网卡链接，直接填在这里
    badge: "按需准备",
    name: "网线、电源和 USB 转网线口",
    summary:
      "用来把墙上网口、R4S 和无线路由器像接水管一样串起来，以及首次设置时把电脑临时连到 R4S。",
    points: [
      "两根普通千兆网线（买商品页写着超五类 Cat5e 或六类 Cat6 的都行；出差带 1–2 米短线好收纳）",
      "两套电源（R4S 和无线路由器各带一套；出国出差别忘了带目的地的插头转换器）",
      "USB 转网线口（USB 网卡）：只有电脑本身没有网线孔时（比如 MacBook、轻薄本）才需要，买普通千兆 USB-C 或 USB-A 转网口即可",
    ],
    cta: "",
    en: {
      badge: "As needed",
      name: "Ethernet cables, power supplies & USB Ethernet adapter",
      summary:
        "Used to chain the wall jack, R4S and Wi-Fi router in order, plus connect your computer straight to the R4S during initial setup.",
      points: [
        "Two standard gigabit Ethernet cables (Cat5e or Cat6); 1–2 m short cables pack nicely for trips",
        "Power supplies for both the R4S and Wi-Fi router, plus a travel plug adapter when heading abroad",
        "USB Ethernet adapter: only needed if your laptop has no Ethernet port (like a MacBook or ultrabook)",
      ],
      cta: "",
    },
  },
];

export const HARDWARE_PRIMARY = HARDWARE_ROUTERS.find((item) => item.recommended) ?? HARDWARE_ROUTERS[0];
