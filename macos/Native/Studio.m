#import "Controls.h"
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

#define R(x,y,w,h) NSMakeRect((x),(y),(w),(h))
#define L(text) [_model local:@text]
#define W(key) (_model.words[@key])

static NSTextField *footnote(NSView *parent, NSRect rect, NSString *text) {
    NSTextField *l=PCLabel(parent,rect,text,12,NSFontWeightRegular);
    l.textColor=NSColor.secondaryLabelColor;
    l.lineBreakMode=NSLineBreakByWordWrapping;
    l.maximumNumberOfLines=3;
    l.cell.wraps=YES;
    l.cell.scrollable=NO;
    return l;
}

@interface PCStudioWindow : NSWindow
@property (weak) PCStudio *owner;
@end

@implementation PCStudioWindow
- (void)keyDown:(NSEvent *)e {
    if (e.keyCode==120) { [_owner pin]; return; } // F2
    if (e.keyCode==53) { [_owner.host dismiss]; return; }
    if (e.keyCode==36 || e.keyCode==76) { [_owner.host apply:_owner.draft]; return; }
    [super keyDown:e];
}
@end

@implementation PCStudio {
    PCPage *_root, *_page;
    PCPick *_drafts[4];
    PCChoice *_audio, *_apply;
    NSTextField *_percent, *_label, *_hint, *_badge;
    NSSlider *_gain;
    NSSegmentedControl *_sizes, *_families;
    NSTimer *_pinTimer;
    NSInteger _countdown;
    NSButton *_pinButton;
    BOOL _fresh;
}

- (instancetype)initWithModel:(PCModel *)model {
    if ((self=[super init])) {
        _model=model;
        PCStudioWindow *window=[[PCStudioWindow alloc] initWithContentRect:R(0,0,936,578)
            styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskClosable|NSWindowStyleMaskMiniaturizable
            backing:NSBackingStoreBuffered defer:NO];
        _window=window;
        window.owner=self;
        window.releasedWhenClosed=NO;
        window.title=@"PawCursor   ·   2.1";
        window.delegate=self;
        window.movableByWindowBackground=YES;
        window.collectionBehavior=NSWindowCollectionBehaviorMoveToActiveSpace;
        _root=[[PCPage alloc] initWithFrame:R(0,0,936,578)];
        window.contentView=_root;
        _stage=[[PCCanvas alloc] initWithFrame:R(20,20,356,287)];
        _stage.stage=YES;
        _stage.clipsToBounds=YES;
        __weak PCStudio *weak=self;
        _stage.input=^(NSInteger buttons, NSInteger scroll){ [weak.host react:buttons scroll:scroll]; };
        _fresh=YES;
    }
    return self;
}
- (void)show {
    if (!_window.visible) {
        for (NSInteger k=0;k<4;k++) _drafts[k]=[_model.slots[k] copy];
        _tab=0;
        _draft=_drafts[_model.live.kind];
        _stage.picture=nil;
        [self refresh];
        if (_fresh) { [_window center]; _fresh=NO; }
    }
    [NSApp activateIgnoringOtherApps:YES];
    [_window deminiaturize:nil];
    [_window makeKeyAndOrderFront:nil];
}
- (BOOL)windowShouldClose:(NSWindow *)window { [_host dismiss]; return NO; }
- (void)windowWillMiniaturize:(NSNotification *)n { [self cancelPin]; }
- (void)windowDidDeminiaturize:(NSNotification *)n { [_host changed]; }
- (void)close {
    [self cancelPin];
    [_window orderOut:nil];
    [_stage clearTrail];
    _stage.picture=nil;
}
- (void)refresh {
    [self cancelPin];
    _root.subviews=@[];
    [_root addSubview:_stage];
    _page=[[PCPage alloc] initWithFrame:R(396,0,540,578)];
    _page.paper=YES;
    [_root addSubview:_page];
    _label=PCLabel(_root,R(24,321,230,28),@"",19,NSFontWeightSemibold);
    _badge=PCLabel(_root,R(249,326,124,20),@"",12,NSFontWeightMedium);
    _badge.alignment=NSTextAlignmentRight;
    _badge.textColor=NSColor.secondaryLabelColor;
    _hint=footnote(_root,R(24,355,352,38),@"");
    PCLine(_root,23,397,350);
    PCLabel(_root,R(24,418,125,20),W("size"),13,NSFontWeightMedium);
    _sizes=[NSSegmentedControl segmentedControlWithLabels:W("sizes") trackingMode:NSSegmentSwitchTrackingSelectOne
        target:self action:@selector(sizeChanged:)];
    _sizes.frame=R(145,410,232,32);
    _sizes.segmentStyle=NSSegmentStyleRounded;
    _sizes.accessibilityLabel=W("size");
    [_root addSubview:_sizes];
    _audio=PCButton(_root,R(18,453,33,34),@"",PCIcon,self,@selector(mute:),0);
    _audio.toolTip=W("mute"); _audio.accessibilityLabel=W("mute");
    PCLabel(_root,R(55,462,115,22),W("audio"),12,NSFontWeightMedium);
    _gain=[NSSlider sliderWithValue:0 minValue:0 maxValue:100 target:self action:@selector(gain:)];
    _gain.frame=R(165,457,159,24);
    _gain.trackFillColor=PCOrange();
    _gain.continuous=YES;
    _gain.accessibilityLabel=W("audio");
    _gain.toolTip=W("volumeTip");
    [_root addSubview:_gain];
    _percent=PCLabel(_root,R(323,462,50,24),@"",12,NSFontWeightRegular);
    _percent.font=[NSFont monospacedDigitSystemFontOfSize:12 weight:NSFontWeightMedium];
    _percent.alignment=NSTextAlignmentRight;
    _apply=PCButton(_root,R(19,508,358,51),W("select"),PCPrimary,self,@selector(apply:),0);
    _apply.art=PCSymbol(@"desktopcomputer",17);
    _apply.keyEquivalent=@"\r";
    [self updateDraft];
    [self refreshPage];
}
- (void)updateVolume {
    NSInteger setting=_model.levels[_draft.kind].integerValue;
    NSInteger gain=[_model gain:_draft.kind];
    _gain.integerValue=setting;
    _percent.stringValue=[NSString stringWithFormat:@"%ld%%",(long)setting];
    _percent.textColor=_model.muted ? NSColor.tertiaryLabelColor : NSColor.secondaryLabelColor;
    _audio.art=PCSymbol(!gain ? @"speaker.slash.fill" : (gain>55 ? @"speaker.wave.3.fill":@"speaker.wave.2.fill"),16);
    _audio.picked=_model.muted;
}
- (void)updateDraft {
    _label.stringValue=[_model name:_draft];
    _label.toolTip=_label.stringValue;
    _stage.kind=_draft.kind;
    _stage.accessibilityLabel=W("preview");
    _badge.stringValue=_model.paused ? W("paused") :
        ([_model.live.values isEqual:_draft.values] ? W("live") : W("preview"));
    if (_draft.kind==PCCat) _hint.stringValue=L("在上方点按试试拍爪，按住 ⌥ 点按可以双爪齐拍。|在上方點按試試拍爪，按住 ⌥ 點按可以雙爪齊拍。|Click above for a swat. Option-click for both paws.|上でクリックしてみよう。⌥ ＋クリックで両手。|위에서 클릭해 보세요. ⌥ 클릭은 양발이에요.|Nhấp vào phía trên để vỗ chân. Giữ ⌥ và nhấp để vỗ cả hai chân.");
    else if (_draft.kind==PCDuo) _hint.stringValue=W("duoTip");
    else if (_draft.group) _hint.stringValue=L("按住 ⌥ 点按，五球就会朝着指针的方向接力跳。|按住 ⌥ 點按，五球就會朝著游標接力跳。|Option-click for a wave toward the pointer.|⌥ ＋クリックでポインタに向かってウェーブ。|⌥ 클릭으로 포인터 방향을 따라 파도타기.|Giữ ⌥ và nhấp để năm quả bóng nhảy nối tiếp về phía con trỏ.");
    else _hint.stringValue=L("点一下跳起来，右键比心，按住 ⌥ 点按一起应援。|點一下跳起來，右鍵比心，按住 ⌥ 點按一起應援。|Click to hop, right-click for hearts, Option-click to cheer.|クリックでジャンプ、右でハート、⌥ で応援。|클릭으로 점프, 우클릭으로 하트, ⌥ 클릭으로 응원.|Nhấp để nhảy, chuột phải để thả tim, giữ ⌥ nhấp để cổ vũ.");
    _sizes.selectedSegment=_draft.size;
    [self updateVolume];
}
- (void)family:(NSInteger)kind {
    if (kind<0 || kind>3) return;
    _draft=_drafts[kind];
    _stage.picture=nil;
    [_stage clearTrail];
    [self updateDraft]; [self refreshPage];
}
- (void)page:(NSInteger)tab { _tab=tab; [self refreshPage]; }
- (void)look:(NSInteger)index {
    if (index<0 || index>=(NSInteger)[_model names:_draft.kind].count) return;
    _draft.index=index;
    [self updateDraft]; [self refreshPage];
}
- (void)sizeChanged:(NSSegmentedControl *)s { _draft.size=s.selectedSegment; [self updateDraft]; }
- (void)gain:(NSSlider *)s {
    _model.levels[_draft.kind]=@(s.integerValue);
    [self updateVolume]; [_host changed];
}
- (void)mute:(id)sender { _model.muted=!_model.muted; [self updateVolume]; [self refreshPage]; [_host changed]; }
- (void)apply:(id)sender { [_host apply:_draft]; }
- (void)selectFamily:(NSSegmentedControl *)s { [self family:s.selectedSegment]; }
- (void)switchTab:(NSButton *)b { [self page:b.tag]; }
- (void)pick:(NSButton *)b { [self look:b.tag]; }
- (void)shuffle:(id)sender {
    uint32_t n=(uint32_t)[_model names:_draft.kind].count;
    if (n>1) [self look:(_draft.index+arc4random_uniform(n-1)+1)%n];
}
- (void)play:(NSButton *)b { [_host playAction:b.tag]; }
- (void)refreshPage {
    [self cancelPin];
    _page.subviews=@[];
    NSArray *icons=@[@"pawprint.fill",@"sparkles",@"cursorarrow",@"gearshape"];
    for (NSInteger t=0;t<4;t++) {
        PCChoice *b=PCButton(_page,R(20+t*126,17,122,40),W("tabs")[t],PCNavigation,self,@selector(switchTab:),t);
        b.art=PCSymbol(icons[t],15);
        b.picked=t==_tab;
    }
    PCLine(_page,22,69,496);
    if (_tab<2) {
        _families=[NSSegmentedControl segmentedControlWithLabels:W("family")
            trackingMode:NSSegmentSwitchTrackingSelectOne target:self action:@selector(selectFamily:)];
        _families.frame=R(19,84,502,36);
        _families.segmentStyle=NSSegmentStyleRounded;
        _families.controlSize=NSControlSizeLarge;
        _families.selectedSegment=_draft.kind;
        _families.accessibilityLabel=W("tabs")[0];
        [_page addSubview:_families];
    }
    switch (_tab) {
        case 0: [self gallery]; break;
        case 1: [self actions]; break;
        case 2: [self toys]; break;
        case 3: [self preferences]; break;
    }
}
- (void)gallery {
    if (_draft.kind==PCDuo) {
        NSImageView *art=[NSImageView imageViewWithImage:[_model thumb:_draft]];
        art.frame=R(169,150,202,139);
        art.imageScaling=NSImageScaleProportionallyUpOrDown;
        [_page addSubview:art];
        NSTextField *title=PCLabel(_page,R(22,295,496,33),[_model name:_draft],22,NSFontWeightSemibold);
        title.alignment=NSTextAlignmentCenter;
        NSTextField *details=footnote(_page,R(55,341,430,60),L("卜卜在前面跳，小猫在后面追。\n试试突然折返，看看谁会从谁的头顶跳过去。|卜卜在前面跳，小貓在後面追。\n試試突然折返，看看誰會從誰的頭頂跳過去。|Bubu leads, Siamese follows.\nChange direction for a little game of leapfrog.|ブブが跳ねて、ネコが追いかける。\n急に折り返してみよう。|앞서 뛰는 부부, 뒤따르는 고양이.\n갑자기 방향을 바꿔 보세요.|Bubu nhảy dẫn đầu, mèo Xiêm đuổi theo.\nThử đổi hướng đột ngột để xem màn nhảy qua đầu nhau."));
        details.alignment=NSTextAlignmentCenter;
        for (NSInteger i=0;i<2;i++) {
            PCChoice *b=PCButton(_page,R(65+i*209,416,201,48),W("figMove")[8+i],PCAction,self,@selector(play:),9+i);
            b.art=PCSymbol(i ? @"moon.stars" : @"figure.run",17);
        }
    } else {
        NSInteger cols=_draft.kind==PCBubu ? 6 : (_draft.kind==PCCat ? 5 : 4);
        CGFloat h=_draft.kind==PCCat ? 121 : 91;
        NSArray *items=[_model names:_draft.kind];
        PCPick *p=[_draft copy];
        for (NSInteger i=0;i<(NSInteger)items.count;i++) {
            p.index=i;
            NSInteger across=_draft.kind==PCCat ? MIN(cols,(NSInteger)items.count-i+i%cols) : cols;
            CGFloat step=504./across;
            PCChoice *b=PCButton(_page,R(21+(i%cols)*step,130+(i/cols)*h,step-6,h-6),
                items[i],PCGallery,self,@selector(pick:),i);
            b.art=[_model thumb:p]; b.picked=i==_draft.index;
            b.toolTip=b.title;
        }
    }
    PCLine(_page,22,507,496);
    if (_draft.kind==PCDuo) {
        PCChoice *b=PCButton(_page,R(21,519,498,39),W("tabs")[1],PCQuiet,self,@selector(switchTab:),1);
        b.art=PCSymbol(@"sparkles",14);
    } else {
        CGFloat width=_draft.figure ? 144:202;
        PCChoice *shuffle=PCButton(_page,R(20,519,width,39),W("random"),PCQuiet,self,@selector(shuffle:),0);
        shuffle.art=PCSymbol(@"shuffle",15);
        if (_draft.figure) {
            PCLabel(_page,R(185,531,75,21),W("place"),12,NSFontWeightMedium);
            NSPopUpButton *placement=[[NSPopUpButton alloc] initWithFrame:R(252,526,131,27) pullsDown:NO];
            [placement addItemsWithTitles:W("places")];
            [placement selectItemAtIndex:_draft.place];
            placement.target=self; placement.action=@selector(placement:);
            placement.accessibilityLabel=W("place");
            [_page addSubview:placement];
            _pinButton=PCButton(_page,R(391,520,128,38),L("3 秒后取点|3 秒後取點|Pin in 3s|3 秒後に固定|3초 후 고정|Ghim sau 3s"),PCQuiet,self,@selector(startPin:),0);
            _pinButton.toolTip=L("也可以移到目标位置后按 F2|也可以移到目標位置後按 F2|Or move to the spot and press F2|ポインタを移動して F2|위치를 정하고 F2|Hoặc di chuột đến vị trí rồi nhấn F2");
        } else {
            PCChoice *b=PCButton(_page,R(254,519,265,39),W("tabs")[1],PCQuiet,self,@selector(switchTab:),1);
            b.art=PCSymbol(@"sparkles",14);
        }
    }
}
- (void)cancelPin {
    [_pinTimer invalidate]; _pinTimer=nil;
    if (_countdown) _window.alphaValue=1;
    _countdown=0;
}
- (void)placement:(NSPopUpButton *)s {
    if (s.indexOfSelectedItem==5) { [self startPin:nil]; return; }
    _draft.place=s.indexOfSelectedItem;
    _draft.display=_draft.place ? PCScreenID(_window.screen) : 0;
    _draft.pinX=_draft.pinY=.5;
    [self updateDraft]; [self refreshPage];
}
- (void)startPin:(id)sender {
    [self cancelPin];
    _window.alphaValue=.62;
    _countdown=3;
    _pinButton.title=@"3…";
    __weak PCStudio *weak=self;
    _pinTimer=[NSTimer scheduledTimerWithTimeInterval:1 repeats:YES block:^(NSTimer *timer) {
        PCStudio *s=weak;
        if (!s) { [timer invalidate]; return; }
        if (--s->_countdown<=0) { [s pin]; return; }
        s->_pinButton.title=[NSString stringWithFormat:@"%ld…",(long)s->_countdown];
    }];
}
- (void)pin {
    if (!_draft.figure) return;
    [self cancelPin];
    _window.alphaValue=1;
    NSPoint now=NSEvent.mouseLocation;
    NSScreen *screen=PCScreen(now,0);
    if (!screen) return;
    NSRect bounds=screen.visibleFrame;
    NSPoint p=PCLocal(now,bounds);
    _draft.place=5;
    _draft.display=PCScreenID(screen);
    _draft.pinX=fmax(0,fmin(1,p.x/bounds.size.width));
    _draft.pinY=fmax(0,fmin(1,p.y/bounds.size.height));
    [self updateDraft]; [self refreshPage];
}
- (void)actions {
    BOOL cat=_draft.kind==PCCat;
    NSArray *symbols=cat ?
        @[@"drop",@"heart",@"hare",@"speaker.wave.2",@"hand.point.left",@"hand.point.right",@"pawprint",
          @"arrow.triangle.2.circlepath",@"sparkles",@"tornado",@"moon.zzz",@"sunrise",@"bolt"] :
        @[@"arrow.up",@"heart",@"arrow.triangle.2.circlepath",@"megaphone",@"waveform",@"moon.zzz",@"star",
          @"face.smiling",@"figure.run",@"moon.stars",@"sun.max"];
    NSArray *names=cat ? W("catMove") : W("figMove");
    NSInteger n=0, cols=cat ? 3 : 2;
    CGFloat step=504./cols;
    for (NSInteger j=0;j<(NSInteger)names.count;j++) {
        if (!cat) {
            if ((j==3 && _draft.group) || (j==4 && !_draft.group)) continue;
            if ((j==6 || j==7) && _draft.model!=0) continue;
            if ((j==8 || j==9) && _draft.kind!=PCDuo) continue;
        }
        PCChoice *b=PCButton(_page,R(21+n%cols*step,134+n/cols*74,step-7,65),
            cat && _draft.index==12 && j==3 ? W("chirp") : names[j],PCAction,self,@selector(play:),j+1);
        b.art=PCSymbol(symbols[j],16);
        n++;
    }
    PCLine(_page,22,512,496);
    footnote(_page,R(24,531,492,43),L("点选动作即可预览。滚动鼠标滚轮或双指滑动，可以让伙伴翻滚。|點選動作即可預覽。捲動滑鼠滾輪或雙指滑動，可以讓夥伴翻滾。|Choose an action to preview. Scroll or swipe with two fingers to roll.|アクションを選んでプレビュー。スクロールや二本指で回転。|동작을 선택해 보세요. 스크롤하거나 두 손가락으로 쓸면 굴러요.|Chọn hành động để xem trước. Cuộn chuột hoặc vuốt hai ngón để lăn."));
}
- (void)toggleRow:(NSString *)text at:(CGFloat)y value:(BOOL)on tag:(NSInteger)tag {
    PCLabel(_page,R(24,y+5,409,24),text,13,NSFontWeightMedium);
    NSSwitch *s=[[NSSwitch alloc] initWithFrame:R(471,y,46,28)];
    s.state=on ? NSControlStateValueOn : NSControlStateValueOff;
    s.target=self; s.action=@selector(toggle:);
    s.tag=tag; s.accessibilityLabel=text;
    [_page addSubview:s];
}
- (void)toggle:(NSSwitch *)s {
    BOOL on=s.state==NSControlStateValueOn;
    switch (s.tag) {
        case 1: _model.play=on; break;
        case 2: _model.trail=on; break;
        case 3: _model.yarn=on; break;
        case 4: _model.muted=on; break;
        case 5: _model.shortcut=on; break;
        case 6: [_host togglePause]; return;
    }
    [_host changed]; [self updateVolume]; [self refreshPage];
}
- (void)chooseToy:(NSButton *)b {
    if (b.tag==6 && !_model.custom) { [self import:nil]; return; }
    _model.toy=b.tag;
    [_stage clearTrail];
    [_host changed]; [self refreshPage];
}
- (void)import:(id)sender {
    NSOpenPanel *panel=NSOpenPanel.openPanel;
    panel.allowedContentTypes=@[UTTypePNG];
    panel.allowsMultipleSelection=NO;
    panel.canChooseDirectories=NO;
    [panel beginSheetModalForWindow:_window completionHandler:^(NSModalResponse response) {
        if (response!=NSModalResponseOK) return;
        if (![self.model importPNG:panel.URL]) {
            NSAlert *alert=[NSAlert new];
            alert.messageText=[self.model local:@"无法读取这张 PNG 图片。|無法讀取這張 PNG 圖片。|Could not read this PNG file.|この PNG を読み込めません。|PNG를 읽을 수 없습니다.|Không thể đọc tệp PNG này."];
            [alert beginSheetModalForWindow:self.window completionHandler:nil];
            return;
        }
        [self.host changed]; [self refreshPage];
    }];
}
- (void)toys {
    footnote(_page,R(23,90,494,47),L("猫咪和小熊猫都能玩。小玩具跟在指针旁，系统箭头和点击位置保持原样。|貓咪和小貓熊都能玩。小玩具跟在游標旁，系統箭頭和點擊位置保持原樣。|Toys work with cats and the red panda. The pointer and click position stay unchanged.|猫とレッサーパンダ用。カーソルの横に表示され、クリック位置は変わりません。|고양이와 레서판다 전용입니다. 포인터와 클릭 위치는 그대로 유지됩니다.|Dùng cho mèo và gấu trúc đỏ. Đồ chơi đi cạnh con trỏ, không đổi mũi tên hay vị trí nhấp."));
    for (NSInteger i=0;i<7;i++) {
        PCChoice *b=PCButton(_page,R(21+(i%4)*126,132+(i/4)*104,120,97),W("toy")[i],
            PCGallery,self,@selector(chooseToy:),i);
        b.art=[_model toyImage:i]; b.picked=i==_model.toy;
    }
    PCChoice *upload=PCButton(_page,R(399,236,120,97),W("openFile"),PCGallery,self,@selector(import:),0);
    upload.art=PCSymbol(@"photo.badge.plus",28);
    upload.toolTip=@"PNG";
    PCLine(_page,22,355,496);
    [self toggleRow:W("reaction") at:383 value:_model.play tag:1];
    [self toggleRow:W("trail") at:439 value:_model.trail tag:2];
    [self toggleRow:W("yarn") at:495 value:_model.yarn tag:3];
}
- (void)language:(NSPopUpButton *)s {
    _model.language=s.indexOfSelectedItem;
    [_host changed]; [self refresh];
}
- (void)restore:(id)sender {
    if (_model.previous) [_host apply:_model.previous];
}
- (void)preferences {
    PCLabel(_page,R(24,101,276,22),W("language"),13,NSFontWeightMedium);
    NSPopUpButton *languages=[[NSPopUpButton alloc] initWithFrame:R(328,95,192,31) pullsDown:NO];
    [languages addItemsWithTitles:_model.data[@"languages"]];
    [languages selectItemAtIndex:_model.language];
    languages.target=self; languages.action=@selector(language:);
    languages.accessibilityLabel=W("language");
    [_page addSubview:languages];
    PCLine(_page,22,146,496);
    [self toggleRow:W("mute") at:165 value:_model.muted tag:4];
    footnote(_page,R(24,197,472,39),W("volumeTip"));
    [self toggleRow:L("暂停桌面伙伴|暫停桌面夥伴|Pause desktop companion|デスクトップの仲間を一時停止|데스크톱 친구 일시정지|Tạm dừng bạn đồng hành") at:244 value:_model.paused tag:6];
    [self toggleRow:L("用 ⌥ P 打开或收起控制台|用 ⌥ P 開啟或收起控制台|Toggle Studio with ⌥ P|⌥ P でパネルを開閉|⌥ P로 패널 열고 닫기|Mở / ẩn Studio bằng ⌥ P") at:299 value:_model.shortcut tag:5];
    NSString *tip=_model.shortcut && !_model.hotkeyAvailable ?
        L("快捷键被占用。可从菜单栏的爪印打开控制台。|快速鍵被占用。可從選單列的爪印開啟控制台。|Shortcut unavailable. Use the paw in the menu bar.|ショートカットは使用中です。メニューバーから開けます。|단축키 사용 중입니다. 메뉴 막대에서 열어 주세요.|Phím tắt đang bị chiếm. Mở Studio từ biểu tượng dấu chân trên thanh menu.") :
        L("从菜单栏的爪印可切换伙伴。按住 ⌥ 点按相当于点击中键。|從選單列的爪印可切換夥伴。按住 ⌥ 點按相當於中鍵。|Use the menu bar paw to switch. Option-click works like a middle click.|メニューバーの肉球で切り替え。⌥ ＋クリックは中クリックです。|메뉴 막대 발바닥으로 전환하세요. ⌥ 클릭은 가운데 클릭입니다.|Dùng dấu chân trên thanh menu để đổi bạn. Giữ ⌥ và nhấp tương đương nhấp chuột giữa.");
    footnote(_page,R(24,340,492,44),tip);
    PCLine(_page,22,399,496);
    NSImageView *icon=[NSImageView imageViewWithImage:[_model image:@"AppIcon"]];
    icon.frame=R(16,414,73,73);
    [_page addSubview:icon];
    PCLabel(_page,R(98,428,360,25),@"PawCursor  2.1",16,NSFontWeightSemibold);
    footnote(_page,R(98,455,404,30),@"macOS   ·   © 2026 miniongk");
    if (_model.previous) {
        NSString *back=[NSString stringWithFormat:@"%@  %@",W("back"),[_model name:_model.previous]];
        PCChoice *b=PCButton(_page,R(20,505,290,43),back,PCQuiet,self,@selector(restore:),0);
        b.art=PCSymbol(@"arrow.uturn.backward",14);
    }
    PCButton(_page,R(317,505,203,43),W("quit"),PCQuiet,NSApp,@selector(terminate:),0);
}
@end
