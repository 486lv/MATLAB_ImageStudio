function ImageProcessingSystem
% 图像处理界面
% 姓名和学号在这里改
    STUDENT_ID = '学号';
    STUDENT_NAME = '姓名';

    origImg = [];
    curImg = [];
    undoStack = {};
    redoStack = {};
    maxUndo = 20;

    COL.bg      = [0.945 0.953 0.965];
    COL.top     = [0.074 0.105 0.168];
    COL.top2    = [0.105 0.151 0.235];
    COL.nav     = [0.109 0.164 0.250];
    COL.navSel  = [0.000 0.480 0.720];
    COL.panel   = [1.000 1.000 1.000];
    COL.panel2  = [0.984 0.988 0.996];
    COL.line    = [0.792 0.831 0.890];
    COL.text    = [0.125 0.145 0.180];
    COL.subtext = [0.350 0.400 0.470];
    COL.green   = [0.100 0.560 0.420];
    COL.orange  = [0.920 0.520 0.150];
    COL.red     = [0.820 0.220 0.220];

    scr = get(0,'ScreenSize');
    W = min(1320, max(1180, scr(3)-80));
    H = min(790, max(720, scr(4)-120));
    fig = figure('Name','图像处理实验台', ...
        'NumberTitle','off', 'MenuBar','none', 'ToolBar','none', ...
        'Color',COL.bg, 'Units','pixels', ...
        'Position',[max(20,(scr(3)-W)/2), max(40,(scr(4)-H)/2), W, H], ...
        'Resize','on', 'CloseRequestFcn',@closeApp);

    h = struct();
    buildLayout();
    buildMenus();
    showCard(1);
    clearDisplay();
    setStatus('请先打开图片。');

%% ========================= 界面搭建 =========================
    function buildLayout()
        pTop = uipanel('Parent',fig,'Units','normalized','Position',[0 0.925 1 0.075], ...
            'BorderType','none','BackgroundColor',COL.top);
        uicontrol('Parent',pTop,'Style','text','Units','normalized', ...
            'Position',[0.018 0.12 0.43 0.70], ...
            'String','图像处理实验台', 'FontSize',18, 'FontWeight','bold', ...
            'ForegroundColor',[1 1 1], 'BackgroundColor',COL.top, ...
            'HorizontalAlignment','left');
        uicontrol('Parent',pTop,'Style','text','Units','normalized', ...
            'Position',[0.435 0.18 0.55 0.58], ...
            'String',['学号：',STUDENT_ID,'    姓名：',STUDENT_NAME], ...
            'FontSize',11.5, 'ForegroundColor',[0.83 0.89 0.98], ...
            'BackgroundColor',COL.top, 'HorizontalAlignment','right');

        pTools = uipanel('Parent',fig,'Units','normalized','Position',[0 0.855 1 0.070], ...
            'BorderType','none','BackgroundColor',COL.panel);
        buildGlobalToolbar(pTools);

        pNav = uipanel('Parent',fig,'Units','normalized','Position',[0 0.048 0.135 0.807], ...
            'BorderType','none','BackgroundColor',COL.nav);
        navNames = {'文件','几何','增强','滤波','边缘/形态','阈值分割','分析'};
        h.nav = zeros(1,numel(navNames));
        for i = 1:numel(navNames)
            h.nav(i) = uicontrol('Parent',pNav,'Style','pushbutton','Units','normalized', ...
                'Position',[0.075, 0.895-(i-1)*0.098, 0.850, 0.076], ...
                'String',navNames{i}, 'FontSize',10.5, 'FontWeight','bold', ...
                'ForegroundColor',[1 1 1], 'BackgroundColor',COL.nav, ...
                'Callback',@(src,evt)showCard(i));
        end
        uicontrol('Parent',pNav,'Style','text','Units','normalized', ...
            'Position',[0.08 0.018 0.84 0.048], 'String','图像处理', ...
            'FontSize',8.5, 'ForegroundColor',[0.55 0.68 0.86], ...
            'BackgroundColor',COL.nav);

        h.pCards = uipanel('Parent',fig,'Units','normalized','Position',[0.145 0.055 0.245 0.790], ...
            'BackgroundColor',COL.bg,'BorderType','none');
        h.cards = cell(1,7);
        h.cards{1} = makeCard('文件与工程');
        h.cards{2} = makeCard('几何变换');
        h.cards{3} = makeCard('图像增强');
        h.cards{4} = makeCard('噪声与滤波');
        h.cards{5} = makeCard('边缘与形态学');
        h.cards{6} = makeCard('阈值分割');
        h.cards{7} = makeCard('分析与导出');

        buildFileCard(h.cards{1});
        buildGeometryCard(h.cards{2});
        buildEnhanceCard(h.cards{3});
        buildFilterCard(h.cards{4});
        buildEdgeCard(h.cards{5});
        buildSegmentCard(h.cards{6});
        buildAnalysisCard(h.cards{7});

        pRight = uipanel('Parent',fig,'Units','normalized','Position',[0.400 0.055 0.590 0.790], ...
            'BorderType','line','HighlightColor',COL.line,'BackgroundColor',COL.panel2);
        makeLabel(pRight,[0.035 0.928 0.43 0.045],'原图','center',12,true,COL.panel2);
        makeLabel(pRight,[0.535 0.928 0.43 0.045],'处理结果','center',12,true,COL.panel2);

        pOrig = uipanel('Parent',pRight,'Units','normalized','Position',[0.030 0.390 0.455 0.535], ...
            'BackgroundColor',[1 1 1],'BorderType','line','HighlightColor',COL.line);
        pRes = uipanel('Parent',pRight,'Units','normalized','Position',[0.515 0.390 0.455 0.535], ...
            'BackgroundColor',[1 1 1],'BorderType','line','HighlightColor',COL.line);
        h.axOrig = axes('Parent',pOrig,'Units','normalized','Position',[0.035 0.035 0.93 0.93]);
        h.axResult = axes('Parent',pRes,'Units','normalized','Position',[0.035 0.035 0.93 0.93]);
        axis(h.axOrig,'off'); axis(h.axResult,'off');

        pInspect = uipanel('Parent',pRight,'Units','normalized','Position',[0.030 0.035 0.940 0.325], ...
            'BackgroundColor',COL.panel,'BorderType','line','HighlightColor',COL.line);
        makeLabel(pInspect,[0.025 0.855 0.32 0.10],'图像概况','left',10.5,true,COL.panel);
        makeLabel(pInspect,[0.390 0.855 0.28 0.10],'灰度直方图预览','left',10.5,true,COL.panel);
        makeLabel(pInspect,[0.685 0.855 0.28 0.10],'操作记录','left',10.5,true,COL.panel);
        h.infoBox = uicontrol('Parent',pInspect,'Style','text','Units','normalized', ...
            'Position',[0.025 0.070 0.330 0.765], 'String','尚未载入图片', ...
            'FontSize',9.2, 'ForegroundColor',COL.subtext, 'BackgroundColor',COL.panel, ...
            'HorizontalAlignment','left');
        h.axHist = axes('Parent',pInspect,'Units','normalized','Position',[0.390 0.135 0.265 0.675]);
        h.logList = uicontrol('Parent',pInspect,'Style','listbox','Units','normalized', ...
            'Position',[0.685 0.070 0.290 0.765], 'String',{'等待操作...'}, ...
            'FontSize',8.5, 'BackgroundColor',[0.985 0.990 1.000]);

        pStatus = uipanel('Parent',fig,'Units','normalized','Position',[0 0 1 0.048], ...
            'BorderType','none','BackgroundColor',COL.top2);
        h.status = uicontrol('Parent',pStatus,'Style','text','Units','normalized', ...
            'Position',[0.010 0.12 0.980 0.72], 'String','就绪', ...
            'FontSize',9.8, 'ForegroundColor',[0.90 0.95 1], ...
            'BackgroundColor',COL.top2, 'HorizontalAlignment','left');
    end

    function buildGlobalToolbar(p)
        h.toolOpen = makeToolbarButton(p,[0.020 0.20 0.080 0.58],'打开',@openImage,COL.navSel,[1 1 1],true);
        h.toolSave = makeToolbarButton(p,[0.125 0.20 0.105 0.58],'保存结果',@saveResult,COL.green,[1 1 1],true);
        h.toolCompare = makeToolbarButton(p,[0.240 0.20 0.105 0.58],'保存对比',@saveCompare,COL.panel2,COL.text,false);
        h.toolUndo = makeToolbarButton(p,[0.370 0.20 0.075 0.58],'撤销',@undoImage,COL.panel2,COL.text,false);
        h.toolRedo = makeToolbarButton(p,[0.455 0.20 0.075 0.58],'重做',@redoImage,COL.panel2,COL.text,false);
        h.toolReset = makeToolbarButton(p,[0.550 0.20 0.095 0.58],'恢复原图',@resetImage,COL.panel2,COL.text,false);
        h.toolCommit = makeToolbarButton(p,[0.655 0.20 0.105 0.58],'结果作原图',@commitResult,COL.panel2,COL.text,false);
        h.toolInfo = makeToolbarButton(p,[0.780 0.20 0.095 0.58],'图像信息',@imageInfo,COL.panel2,COL.text,false);
    end

    function p = makeCard(titleStr)
        p = uipanel('Parent',h.pCards,'Units','normalized','Position',[0 0 1 1], ...
            'Title',['  ',titleStr,'  '], 'FontSize',11, 'FontWeight','bold', ...
            'ForegroundColor',COL.top, 'BackgroundColor',COL.panel, ...
            'BorderType','line','HighlightColor',COL.line,'Visible','off');
    end

    function buildFileCard(p)
        makeButton(p,[0.08 0.875 0.84 0.070],'打开图片',@openImage,COL.navSel,[1 1 1],true);
        makeButton(p,[0.08 0.790 0.84 0.064],'保存处理结果',@saveResult,COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.705 0.84 0.064],'保存对比图',@saveCompare,COL.panel2,COL.text,false);
        makeSeparator(p,0.645);
        makeButton(p,[0.08 0.560 0.40 0.064],'撤销',@undoImage,COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.560 0.40 0.064],'重做',@redoImage,COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.475 0.40 0.064],'恢复原图',@resetImage,COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.475 0.40 0.064],'结果作原图',@commitResult,COL.panel2,COL.text,false);
        makeSeparator(p,0.415);
        makeButton(p,[0.08 0.340 0.84 0.064],'图像信息',@imageInfo,COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.095 0.84 0.064],'退出',@closeApp,[0.93 0.94 0.96],COL.text,false);
        makeNote(p,[0.08 0.210 0.84 0.058],'打开图片后，处理结果会显示在右侧。');
    end

    function buildGeometryCard(p)
        makeLabel(p,[0.08 0.895 0.84 0.045],'旋转角度（度）','left',9.5,false,COL.panel);
        h.angleEdit = makeEdit(p,[0.08 0.842 0.34 0.052],'30');
        makeButton(p,[0.46 0.842 0.46 0.052],'应用旋转',@applyRotate,COL.navSel,[1 1 1],true);
        h.angleSlider = uicontrol('Parent',p,'Style','slider','Units','normalized', ...
            'Position',[0.08 0.785 0.84 0.038], 'Min',-180,'Max',180,'Value',30, ...
            'Callback',@angleSliderChanged);
        makeButton(p,[0.08 0.700 0.40 0.058],'左转90°',@(s,e)quickRotate(90),COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.700 0.40 0.058],'右转90°',@(s,e)quickRotate(-90),COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.620 0.40 0.058],'水平镜像',@(s,e)flipImage(2),COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.620 0.40 0.058],'垂直镜像',@(s,e)flipImage(1),COL.panel2,COL.text,false);
        makeSeparator(p,0.575);
        makeLabel(p,[0.08 0.520 0.84 0.045],'缩放比例','left',9.5,false,COL.panel);
        h.scaleEdit = makeEdit(p,[0.08 0.468 0.34 0.052],'0.75');
        makeButton(p,[0.46 0.468 0.46 0.052],'缩放',@scaleImage,COL.panel2,COL.text,false);
        makeLabel(p,[0.08 0.395 0.84 0.045],'固定尺寸（宽 × 高）','left',9.5,false,COL.panel);
        h.widthEdit = makeEdit(p,[0.08 0.343 0.25 0.052],'640');
        makeLabel(p,[0.35 0.348 0.05 0.040],'×','center',10,false,COL.panel);
        h.heightEdit = makeEdit(p,[0.41 0.343 0.25 0.052],'480');
        makeButton(p,[0.69 0.343 0.23 0.052],'重设',@resizeFixed,COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.255 0.40 0.058],'交互裁剪',@cropImage,COL.orange,[1 1 1],true);
        makeButton(p,[0.52 0.255 0.40 0.058],'中心裁剪',@centerCrop,COL.panel2,COL.text,false);
        makeNote(p,[0.08 0.105 0.84 0.115],'交互裁剪：在右侧“处理结果”图上拖框，双击/回车确认。');
    end

    function buildEnhanceCard(p)
        makeButton(p,[0.08 0.875 0.40 0.058],'灰度化',@toGray,COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.875 0.40 0.058],'反色',@invertImage,COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.797 0.40 0.058],'自动对比度',@autoContrast,COL.navSel,[1 1 1],true);
        makeButton(p,[0.52 0.797 0.40 0.058],'直方图均衡',@histEqualize,COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.719 0.40 0.058],'局部增强',@localContrast,COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.719 0.40 0.058],'柔和降低',@softenContrast,COL.panel2,COL.text,false);
        makeSeparator(p,0.672);
        makeLabel(p,[0.08 0.620 0.84 0.045],'亮度调整','left',9.5,false,COL.panel);
        h.brightSlider = uicontrol('Parent',p,'Style','slider','Units','normalized', ...
            'Position',[0.08 0.573 0.58 0.038], 'Min',-100,'Max',100,'Value',0, ...
            'Callback',@brightnessSliderChanged);
        h.brightEdit = makeEdit(p,[0.70 0.566 0.22 0.052],'0');
        makeButton(p,[0.08 0.492 0.40 0.058],'应用亮度',@applyBrightness,COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.492 0.40 0.058],'重置滑块',@resetBrightSlider,COL.panel2,COL.text,false);
        makeLabel(p,[0.08 0.420 0.84 0.045],'Gamma（<1 变亮，>1 变暗）','left',9.5,false,COL.panel);
        h.gammaEdit = makeEdit(p,[0.08 0.368 0.34 0.052],'0.85');
        makeButton(p,[0.46 0.368 0.46 0.052],'Gamma 校正',@gammaCorrect,COL.panel2,COL.text,false);
        makeSeparator(p,0.315);
        makeButton(p,[0.08 0.238 0.40 0.058],'复古色调',@sepiaImage,COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.238 0.40 0.058],'伪彩色',@pseudoColor,COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.158 0.84 0.058],'RGB 通道分离显示',@showChannels,COL.panel2,COL.text,false);
        makeNote(p,[0.08 0.055 0.84 0.070],'增强类功能都作用在当前结果上，可连续叠加。');
    end

    function buildFilterCard(p)
        makeLabel(p,[0.08 0.900 0.84 0.040],'噪声类型','left',9.5,false,COL.panel);
        h.noisePop = makePopup(p,[0.08 0.850 0.84 0.052],{'椒盐噪声','高斯噪声','斑点噪声'});
        makeLabel(p,[0.08 0.785 0.84 0.040],'强度/方差','left',9.5,false,COL.panel);
        h.noiseEdit = makeEdit(p,[0.08 0.735 0.34 0.052],'0.03');
        makeButton(p,[0.46 0.735 0.46 0.052],'添加噪声',@addNoise,COL.orange,[1 1 1],true);
        makeSeparator(p,0.685);
        makeButton(p,[0.08 0.605 0.40 0.058],'中值滤波',@medianFilter,COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.605 0.40 0.058],'均值滤波',@meanFilter,COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.525 0.40 0.058],'高斯滤波',@gaussianFilter,COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.525 0.40 0.058],'运动模糊',@motionBlur,COL.panel2,COL.text,false);
        makeSeparator(p,0.475);
        makeButton(p,[0.08 0.395 0.40 0.058],'锐化',@sharpenImage,COL.navSel,[1 1 1],true);
        makeButton(p,[0.52 0.395 0.40 0.058],'拉普拉斯增强',@laplaceEnhance,COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.315 0.40 0.058],'浮雕效果',@embossImage,COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.315 0.40 0.058],'轻微平滑',@smoothSmall,COL.panel2,COL.text,false);
        makeNote(p,[0.08 0.125 0.84 0.120],'加噪声后可以直接试中值、均值或高斯滤波。');
    end

    function buildEdgeCard(p)
        makeLabel(p,[0.08 0.900 0.84 0.040],'边缘算子','left',9.5,false,COL.panel);
        h.edgePop = makePopup(p,[0.08 0.850 0.84 0.052],{'Sobel','Prewitt','Roberts','Canny','LoG'});
        makeButton(p,[0.08 0.765 0.84 0.060],'执行边缘检测',@edgeDetect,COL.navSel,[1 1 1],true);
        makeButton(p,[0.08 0.685 0.40 0.058],'边缘叠加',@overlayEdges,COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.685 0.40 0.058],'梯度幅值',@gradientMagnitude,COL.panel2,COL.text,false);
        makeSeparator(p,0.635);
        makeLabel(p,[0.08 0.585 0.84 0.040],'形态学方法','left',9.5,false,COL.panel);
        h.morphPop = makePopup(p,[0.08 0.535 0.84 0.052],{'膨胀','腐蚀','开运算','闭运算','顶帽','底帽'});
        makeLabel(p,[0.08 0.472 0.84 0.040],'结构元素半径','left',9.5,false,COL.panel);
        h.morphRadiusEdit = makeEdit(p,[0.08 0.422 0.34 0.052],'3');
        makeButton(p,[0.46 0.422 0.46 0.052],'应用形态学',@morphology,COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.335 0.40 0.058],'细节增强',@detailBoost,COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.335 0.40 0.058],'轮廓提取',@contourExtract,COL.panel2,COL.text,false);
        makeNote(p,[0.08 0.105 0.84 0.140],'边缘检测会先转灰度；边缘叠加会把检测到的轮廓标在彩色结果上。');
    end

    function buildSegmentCard(p)
        makeLabel(p,[0.08 0.895 0.84 0.045],'阈值分割方法（下拉菜单）','left',9.5,false,COL.panel);
        h.segMethodPop = makePopup(p,[0.08 0.842 0.84 0.052],{'Qtsu/Otsu 最大类间方差','手动输入阈值'});
        makeLabel(p,[0.08 0.775 0.84 0.040],'结果形式（选项点）','left',9.5,false,COL.panel);
        h.segGroup = uibuttongroup('Parent',p,'Units','normalized','Position',[0.08 0.608 0.84 0.156], ...
            'BorderType','line','BackgroundColor',COL.panel,'HighlightColor',COL.line);
        h.rbBinary = uicontrol('Parent',h.segGroup,'Style','radiobutton','Units','normalized', ...
            'Position',[0.055 0.58 0.88 0.34], 'String','二值黑白图', 'Value',1, ...
            'BackgroundColor',COL.panel,'FontSize',9.2);
        h.rbColorKeep = uicontrol('Parent',h.segGroup,'Style','radiobutton','Units','normalized', ...
            'Position',[0.055 0.10 0.88 0.34], 'String','彩色前景抠取', ...
            'BackgroundColor',COL.panel,'FontSize',9.2);
        h.invertMaskChk = uicontrol('Parent',p,'Style','checkbox','Units','normalized', ...
            'Position',[0.08 0.545 0.84 0.040], 'String','反选掩膜', ...
            'Value',0,'BackgroundColor',COL.panel,'FontSize',9.2);
        makeButton(p,[0.08 0.468 0.84 0.062],'执行阈值分割',@thresholdSegment,COL.navSel,[1 1 1],true);
        makeSeparator(p,0.420);
        makeLabel(p,[0.08 0.370 0.84 0.045],'HSV 颜色范围分割','left',9.5,false,COL.panel);
        makeLabel(p,[0.08 0.320 0.18 0.040],'H最小','left',8.8,false,COL.panel);
        makeLabel(p,[0.36 0.320 0.18 0.040],'H最大','left',8.8,false,COL.panel);
        h.hMinEdit = makeEdit(p,[0.08 0.270 0.22 0.050],'0.05');
        h.hMaxEdit = makeEdit(p,[0.36 0.270 0.22 0.050],'0.18');
        makeButton(p,[0.64 0.270 0.28 0.050],'分割',@hsvSegment,COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.195 0.40 0.055],'保留亮区',@brightRegionSegment,COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.195 0.40 0.055],'保留暗区',@darkRegionSegment,COL.panel2,COL.text,false);
        makeNote(p,[0.08 0.060 0.84 0.105],'自动阈值用 qtsu.m，手动阈值会弹出输入框。');
    end

    function buildAnalysisCard(p)
        makeButton(p,[0.08 0.875 0.84 0.060],'显示完整直方图',@showHistogram,COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.795 0.84 0.060],'显示 RGB 通道',@showChannels,COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.715 0.84 0.060],'与原图差异图',@showDifference,COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.635 0.84 0.060],'二值区域统计',@regionStats,COL.panel2,COL.text,false);
        makeSeparator(p,0.585);
        makeButton(p,[0.08 0.505 0.40 0.058],'复制结果窗口',@popResult,COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.505 0.40 0.058],'并排预览',@popCompare,COL.panel2,COL.text,false);
        makeButton(p,[0.08 0.425 0.40 0.058],'导出掩膜',@exportMask,COL.panel2,COL.text,false);
        makeButton(p,[0.52 0.425 0.40 0.058],'清空记录',@clearLog,COL.panel2,COL.text,false);
        makeNote(p,[0.08 0.210 0.84 0.135],'区域统计适合阈值分割后的二值图，会给出面积、周长、连通域数量等信息。');
    end

    function buildMenus()
        mFile = uimenu(fig,'Text','文件');
        uimenu(mFile,'Text','打开图片','Callback',@openImage);
        uimenu(mFile,'Text','保存处理结果','Callback',@saveResult);
        uimenu(mFile,'Text','保存对比图','Callback',@saveCompare);
        uimenu(mFile,'Text','退出','Separator','on','Callback',@closeApp);

        mEdit = uimenu(fig,'Text','编辑');
        uimenu(mEdit,'Text','撤销','Callback',@undoImage);
        uimenu(mEdit,'Text','重做','Callback',@redoImage);
        uimenu(mEdit,'Text','恢复原图','Callback',@resetImage);

        mView = uimenu(fig,'Text','查看');
        uimenu(mView,'Text','直方图','Callback',@showHistogram);
        uimenu(mView,'Text','RGB 通道','Callback',@showChannels);
        uimenu(mView,'Text','图像信息','Callback',@imageInfo);
    end

%% ========================= 小控件工具 =========================
    function b = makeButton(parent,pos,str,cb,bg,fg,boldFlag)
        if nargin < 7, boldFlag = false; end
        fw = 'normal'; if boldFlag, fw = 'bold'; end
        b = uicontrol('Parent',parent,'Style','pushbutton','Units','normalized', ...
            'Position',pos,'String',str,'FontSize',9.7,'FontWeight',fw, ...
            'ForegroundColor',fg,'BackgroundColor',bg,'Callback',cb);
    end

    function b = makeToolbarButton(parent,pos,str,cb,bg,fg,boldFlag)
        if nargin < 7, boldFlag = false; end
        fw = 'normal'; if boldFlag, fw = 'bold'; end
        b = uicontrol('Parent',parent,'Style','pushbutton','Units','normalized', ...
            'Position',pos,'String',str,'FontSize',9.4,'FontWeight',fw, ...
            'ForegroundColor',fg,'BackgroundColor',bg,'Callback',cb);
    end

    function e = makeEdit(parent,pos,str)
        e = uicontrol('Parent',parent,'Style','edit','Units','normalized', ...
            'Position',pos,'String',str,'FontSize',9.4, ...
            'BackgroundColor',[1 1 1],'ForegroundColor',COL.text);
    end

    function p = makePopup(parent,pos,items)
        p = uicontrol('Parent',parent,'Style','popupmenu','Units','normalized', ...
            'Position',pos,'String',items,'FontSize',9.4, ...
            'BackgroundColor',[1 1 1],'ForegroundColor',COL.text);
    end

    function t = makeLabel(parent,pos,str,align,fs,boldFlag,bg)
        if nargin < 7, bg = COL.panel; end
        fw = 'normal'; if boldFlag, fw = 'bold'; end
        t = uicontrol('Parent',parent,'Style','text','Units','normalized', ...
            'Position',pos,'String',str,'FontSize',fs,'FontWeight',fw, ...
            'HorizontalAlignment',align,'ForegroundColor',COL.text,'BackgroundColor',bg);
    end

    function makeNote(parent,pos,str)
        uicontrol('Parent',parent,'Style','text','Units','normalized', ...
            'Position',pos,'String',str,'FontSize',8.4, ...
            'HorizontalAlignment','left','ForegroundColor',COL.subtext,'BackgroundColor',COL.panel);
    end

    function makeSeparator(parent,y)
        uipanel('Parent',parent,'Units','normalized','Position',[0.08 y 0.84 0.003], ...
            'BorderType','none','BackgroundColor',COL.line);
    end

    function showCard(idx)
        for k = 1:numel(h.cards)
            set(h.cards{k},'Visible','off');
        end
        set(h.cards{idx},'Visible','on');
        set(h.nav,'BackgroundColor',COL.nav);
        set(h.nav(idx),'BackgroundColor',COL.navSel);
    end

%% ========================= 公共逻辑 =========================
    function tf = hasImage()
        tf = ~isempty(curImg);
        if ~tf
            warndlg('请先打开一张图片。','提示');
            setStatus('当前没有图片。');
        end
    end

    function I = normalizeImage(I)
        if isempty(I), return; end
        if ndims(I) > 3
            I = I(:,:,:,1);
        end
        if islogical(I)
            I = uint8(I) * 255;
        elseif isa(I,'uint8')
            % keep
        elseif isa(I,'uint16')
            I = im2uint8(I);
        elseif isa(I,'double') || isa(I,'single')
            if max(I(:)) > 1
                I = mat2gray(I);
            end
            I = im2uint8(I);
        else
            I = im2uint8(mat2gray(double(I)));
        end
    end

    function pushUndo()
        if isempty(curImg), return; end
        undoStack{end+1} = curImg;
        if numel(undoStack) > maxUndo
            undoStack = undoStack(end-maxUndo+1:end);
        end
        redoStack = {};
    end

    function applyImage(newImg,msg)
        if isempty(newImg), return; end
        pushUndo();
        curImg = normalizeImage(newImg);
        refreshAll();
        addLog(msg);
        setStatus(msg);
    end

    function refreshAll()
        displayImages();
        updateInfo();
        updateHistPreview();
        updateToolbarState();
    end

    function displayImages()
        if isempty(origImg)
            cla(h.axOrig); axis(h.axOrig,'off');
            text(0.5,0.5,'原图区域','Parent',h.axOrig,'HorizontalAlignment','center','Color',[0.55 0.60 0.68]);
        else
            imshow(origImg,'Parent',h.axOrig);
            axis(h.axOrig,'image','off');
        end
        if isempty(curImg)
            cla(h.axResult); axis(h.axResult,'off');
            text(0.5,0.5,'处理结果区域','Parent',h.axResult,'HorizontalAlignment','center','Color',[0.55 0.60 0.68]);
        else
            imshow(curImg,'Parent',h.axResult);
            axis(h.axResult,'image','off');
        end
    end

    function clearDisplay()
        cla(h.axOrig); axis(h.axOrig,'off');
        cla(h.axResult); axis(h.axResult,'off');
        cla(h.axHist); axis(h.axHist,'off');
        set(h.infoBox,'String','尚未载入图片');
        updateToolbarState();
    end

    function updateToolbarState()
        if ~isfield(h,'toolSave') || ~ishandle(h.toolSave), return; end
        hasCur = ~isempty(curImg);
        set([h.toolSave h.toolCompare h.toolReset h.toolCommit h.toolInfo], ...
            'Enable',onOff(hasCur));
        set(h.toolUndo,'Enable',onOff(~isempty(undoStack)));
        set(h.toolRedo,'Enable',onOff(~isempty(redoStack)));
    end

    function s = onOff(tf)
        if tf
            s = 'on';
        else
            s = 'off';
        end
    end

    function updateInfo()
        if isempty(curImg)
            set(h.infoBox,'String','尚未载入图片');
            return;
        end
        [hh,ww,cc] = size(curImg);
        g = toGray8(curImg);
        msg = sprintf(['当前结果\n', ...
            '尺寸：%d × %d\n', ...
            '通道：%d\n', ...
            '类型：%s\n', ...
            '灰度均值：%.2f\n', ...
            '灰度标准差：%.2f\n', ...
            '撤销步数：%d'], ...
            ww,hh,cc,class(curImg),mean(double(g(:))),std(double(g(:))),numel(undoStack));
        set(h.infoBox,'String',msg);
    end

    function updateHistPreview()
        cla(h.axHist);
        if isempty(curImg)
            axis(h.axHist,'off');
            return;
        end
        g = toGray8(curImg);
        counts = imhist(g);
        bar(h.axHist,0:255,counts,1,'FaceColor',[0.20 0.43 0.72],'EdgeColor','none');
        xlim(h.axHist,[0 255]);
        set(h.axHist,'FontSize',8,'Box','on');
        grid(h.axHist,'on');
    end

    function addLog(msg)
        if ~isfield(h,'logList') || ~ishandle(h.logList), return; end
        old = get(h.logList,'String');
        if ischar(old), old = {old}; end
        if numel(old)==1 && strcmp(old{1},'等待操作...')
            old = {};
        end
        line = [datestr(now,'HH:MM:ss'),'  ',msg];
        old = [{line}; old(:)];
        if numel(old) > 45, old = old(1:45); end
        set(h.logList,'String',old,'Value',1);
    end

    function setStatus(msg)
        if isfield(h,'status') && ishandle(h.status)
            set(h.status,'String',['  ',msg]);
        end
    end

    function g = toGray8(I)
        I = normalizeImage(I);
        if size(I,3) == 3
            g = rgb2gray(I);
        else
            g = I;
        end
    end

    function R = ensureRGB(I)
        I = normalizeImage(I);
        if size(I,3)==1
            R = repmat(I,[1 1 3]);
        else
            R = I;
        end
    end

    function out = applyChannels(I,fun)
        I = normalizeImage(I);
        if size(I,3)==3
            out = I;
            for kk = 1:3
                out(:,:,kk) = fun(I(:,:,kk));
            end
        else
            out = fun(I);
        end
    end

    function out = clipUint8(x)
        out = uint8(min(max(round(x),0),255));
    end

    function val = readNumber(editHandle,defaultValue)
        val = str2double(get(editHandle,'String'));
        if isnan(val)
            val = defaultValue;
            set(editHandle,'String',num2str(defaultValue));
        end
    end

%% ========================= 文件操作 =========================
    function openImage(~,~)
        [f,p] = uigetfile({'*.jpg;*.jpeg;*.png;*.bmp;*.tif;*.tiff;*.gif','图像文件';'*.*','所有文件'},'选择图片');
        if isequal(f,0), return; end
        try
            [I,map] = imread(fullfile(p,f));
            if ~isempty(map)
                I = ind2rgb(I,map);
            end
            origImg = normalizeImage(I);
            curImg = origImg;
            undoStack = {}; redoStack = {};
            refreshAll();
            addLog(['打开图片：',f]);
            setStatus(['已打开：',fullfile(p,f)]);
        catch ME
            errordlg(['读取失败：',ME.message],'错误');
        end
    end

    function saveResult(~,~)
        if ~hasImage(), return; end
        [f,p] = uiputfile({'*.png','PNG 图片';'*.jpg','JPEG 图片';'*.bmp','BMP 图片';'*.tif','TIFF 图片'}, ...
            '保存处理结果','result.png');
        if isequal(f,0), return; end
        try
            imwrite(curImg,fullfile(p,f));
            addLog(['保存结果：',f]);
            setStatus(['已保存：',fullfile(p,f)]);
        catch ME
            errordlg(['保存失败：',ME.message],'错误');
        end
    end

    function saveCompare(~,~)
        if ~hasImage(), return; end
        [f,p] = uiputfile({'*.png','PNG 图片';'*.jpg','JPEG 图片'},'保存对比图','compare.png');
        if isequal(f,0), return; end
        try
            C = makeCompareImage();
            imwrite(C,fullfile(p,f));
            addLog(['保存对比图：',f]);
            setStatus(['已保存对比图：',fullfile(p,f)]);
        catch ME
            errordlg(['保存失败：',ME.message],'错误');
        end
    end

    function C = makeCompareImage()
        A = ensureRGB(origImg);
        B = ensureRGB(curImg);
        targetH = max(size(A,1),size(B,1));
        aw = max(1,round(size(A,2) * targetH / size(A,1)));
        bw = max(1,round(size(B,2) * targetH / size(B,1)));
        A = imresize(A,[targetH aw]);
        B = imresize(B,[targetH bw]);
        gap = uint8(245 * ones(targetH,18,3));
        C = [A gap B];
    end

    function undoImage(~,~)
        if isempty(undoStack)
            setStatus('没有可撤销的步骤。');
            return;
        end
        redoStack{end+1} = curImg;
        curImg = undoStack{end};
        undoStack(end) = [];
        refreshAll();
        addLog('撤销');
        setStatus('已撤销一步。');
    end

    function redoImage(~,~)
        if isempty(redoStack)
            setStatus('没有可重做的步骤。');
            return;
        end
        undoStack{end+1} = curImg;
        curImg = redoStack{end};
        redoStack(end) = [];
        refreshAll();
        addLog('重做');
        setStatus('已重做一步。');
    end

    function resetImage(~,~)
        if isempty(origImg)
            warndlg('尚未打开图片。','提示');
            return;
        end
        pushUndo();
        curImg = origImg;
        refreshAll();
        addLog('恢复原图');
        setStatus('已恢复为原图。');
    end

    function commitResult(~,~)
        if ~hasImage(), return; end
        origImg = curImg;
        undoStack = {}; redoStack = {};
        refreshAll();
        addLog('结果已设为新的原图');
        setStatus('当前结果已设为新的原图。');
    end

    function imageInfo(~,~)
        if ~hasImage(), return; end
        [r,c,ch] = size(curImg);
        g = toGray8(curImg);
        msg = {['宽度：',num2str(c),' 像素'], ...
               ['高度：',num2str(r),' 像素'], ...
               ['通道数：',num2str(ch)], ...
               ['数据类型：',class(curImg)], ...
               ['灰度均值：',num2str(mean(double(g(:))),'%.2f')], ...
               ['灰度标准差：',num2str(std(double(g(:))),'%.2f')]};
        msgbox(msg,'图像信息');
    end

    function closeApp(~,~)
        delete(fig);
    end

%% ========================= 几何变换 =========================
    function angleSliderChanged(src,~)
        v = round(get(src,'Value'));
        set(h.angleEdit,'String',num2str(v));
        setStatus(['旋转角度设为 ',num2str(v),'°，点击“应用旋转”执行。']);
    end

    function applyRotate(~,~)
        if ~hasImage(), return; end
        a = readNumber(h.angleEdit,0);
        set(h.angleSlider,'Value',max(-180,min(180,a)));
        newImg = imrotate(curImg,a,'bilinear','loose');
        applyImage(newImg,['旋转 ',num2str(a),'°']);
    end

    function quickRotate(a)
        if ~hasImage(), return; end
        newImg = imrotate(curImg,a,'bilinear','loose');
        applyImage(newImg,['快速旋转 ',num2str(a),'°']);
    end

    function flipImage(dim)
        if ~hasImage(), return; end
        newImg = flip(curImg,dim);
        if dim == 2
            msg = '水平镜像';
        else
            msg = '垂直镜像';
        end
        applyImage(newImg,msg);
    end

    function scaleImage(~,~)
        if ~hasImage(), return; end
        s = readNumber(h.scaleEdit,1);
        if s <= 0
            warndlg('缩放比例必须大于 0。','提示'); return;
        end
        newImg = imresize(curImg,s);
        applyImage(newImg,['缩放：',num2str(s),' 倍']);
    end

    function resizeFixed(~,~)
        if ~hasImage(), return; end
        w = round(readNumber(h.widthEdit,size(curImg,2)));
        hh = round(readNumber(h.heightEdit,size(curImg,1)));
        if w <= 0 || hh <= 0
            warndlg('宽度和高度必须大于 0。','提示'); return;
        end
        newImg = imresize(curImg,[hh w]);
        applyImage(newImg,['固定尺寸：',num2str(w),'×',num2str(hh)]);
    end

    function cropImage(~,~)
        if ~hasImage(), return; end
        setStatus('请在右侧处理结果图上拖拽裁剪框，双击或回车确认。');
        axes(h.axResult);
        try
            cropped = imcrop;
        catch ME
            setStatus(['裁剪取消或失败：',ME.message]);
            return;
        end
        if isempty(cropped)
            setStatus('裁剪已取消。');
        else
            applyImage(cropped,'交互裁剪');
        end
    end

    function centerCrop(~,~)
        if ~hasImage(), return; end
        [r,c,~] = size(curImg);
        sideH = round(r * 0.72);
        sideW = round(c * 0.72);
        y1 = max(1, floor((r-sideH)/2));
        x1 = max(1, floor((c-sideW)/2));
        rect = [x1 y1 sideW sideH];
        newImg = imcrop(curImg,rect);
        applyImage(newImg,'中心裁剪 72%');
    end

%% ========================= 图像增强 =========================
    function toGray(~,~)
        if ~hasImage(), return; end
        applyImage(toGray8(curImg),'灰度化');
    end

    function invertImage(~,~)
        if ~hasImage(), return; end
        applyImage(imcomplement(curImg),'反色');
    end

    function autoContrast(~,~)
        if ~hasImage(), return; end
        if size(curImg,3)==3
            newImg = applyChannels(curImg,@(x)imadjust(x,stretchlim(x,[0.01 0.99]),[]));
        else
            newImg = imadjust(curImg,stretchlim(curImg,[0.01 0.99]),[]);
        end
        applyImage(newImg,'自动对比度增强');
    end

    function histEqualize(~,~)
        if ~hasImage(), return; end
        if size(curImg,3)==3
            ycc = rgb2ycbcr(curImg);
            ycc(:,:,1) = histeq(ycc(:,:,1));
            newImg = ycbcr2rgb(ycc);
        else
            newImg = histeq(curImg);
        end
        applyImage(newImg,'直方图均衡化');
    end

    function localContrast(~,~)
        if ~hasImage(), return; end
        if size(curImg,3)==3
            ycc = rgb2ycbcr(curImg);
            ycc(:,:,1) = adapthisteq(ycc(:,:,1));
            newImg = ycbcr2rgb(ycc);
        else
            newImg = adapthisteq(curImg);
        end
        applyImage(newImg,'局部对比度增强');
    end

    function softenContrast(~,~)
        if ~hasImage(), return; end
        x = double(curImg);
        newImg = clipUint8((x - 128) * 0.65 + 128);
        applyImage(newImg,'柔和降低对比度');
    end

    function brightnessSliderChanged(src,~)
        v = round(get(src,'Value'));
        set(h.brightEdit,'String',num2str(v));
        setStatus(['亮度偏移设为 ',num2str(v),'，点击“应用亮度”执行。']);
    end

    function applyBrightness(~,~)
        if ~hasImage(), return; end
        v = readNumber(h.brightEdit,0);
        set(h.brightSlider,'Value',max(-100,min(100,v)));
        newImg = clipUint8(double(curImg) + v);
        applyImage(newImg,['亮度调整：',num2str(v)]);
    end

    function resetBrightSlider(~,~)
        set(h.brightSlider,'Value',0);
        set(h.brightEdit,'String','0');
        setStatus('亮度滑块已重置。');
    end

    function gammaCorrect(~,~)
        if ~hasImage(), return; end
        gm = readNumber(h.gammaEdit,1);
        if gm <= 0
            warndlg('Gamma 必须大于 0。','提示'); return;
        end
        x = im2double(curImg);
        newImg = im2uint8(x .^ gm);
        applyImage(newImg,['Gamma 校正：',num2str(gm)]);
    end

    function sepiaImage(~,~)
        if ~hasImage(), return; end
        I = im2double(ensureRGB(curImg));
        R = I(:,:,1); G = I(:,:,2); B = I(:,:,3);
        sr = 0.393*R + 0.769*G + 0.189*B;
        sg = 0.349*R + 0.686*G + 0.168*B;
        sb = 0.272*R + 0.534*G + 0.131*B;
        applyImage(im2uint8(min(cat(3,sr,sg,sb),1)),'复古色调');
    end

    function pseudoColor(~,~)
        if ~hasImage(), return; end
        g = toGray8(curImg);
        cmap = jet(256);
        idx = double(g) + 1;
        newImg = ind2rgb(idx,cmap);
        applyImage(im2uint8(newImg),'伪彩色映射');
    end

%% ========================= 滤波去噪 =========================
    function addNoise(~,~)
        if ~hasImage(), return; end
        amount = readNumber(h.noiseEdit,0.03);
        amount = max(0,min(1,amount));
        switch get(h.noisePop,'Value')
            case 1
                newImg = imnoise(curImg,'salt & pepper',amount);
                msg = ['添加椒盐噪声：',num2str(amount)];
            case 2
                newImg = imnoise(curImg,'gaussian',0,amount);
                msg = ['添加高斯噪声：',num2str(amount)];
            otherwise
                newImg = imnoise(curImg,'speckle',amount);
                msg = ['添加斑点噪声：',num2str(amount)];
        end
        applyImage(newImg,msg);
    end

    function medianFilter(~,~)
        if ~hasImage(), return; end
        newImg = applyChannels(curImg,@(x)medfilt2(x,[3 3]));
        applyImage(newImg,'中值滤波 3×3');
    end

    function meanFilter(~,~)
        if ~hasImage(), return; end
        newImg = imfilter(curImg,fspecial('average',[3 3]),'replicate');
        applyImage(newImg,'均值滤波 3×3');
    end

    function gaussianFilter(~,~)
        if ~hasImage(), return; end
        newImg = imfilter(curImg,fspecial('gaussian',[5 5],1.2),'replicate');
        applyImage(newImg,'高斯滤波 5×5');
    end

    function motionBlur(~,~)
        if ~hasImage(), return; end
        hMotion = fspecial('motion',14,25);
        newImg = imfilter(curImg,hMotion,'replicate');
        applyImage(newImg,'运动模糊');
    end

    function sharpenImage(~,~)
        if ~hasImage(), return; end
        try
            newImg = imsharpen(curImg,'Radius',1.6,'Amount',1.1);
        catch
            hSharp = fspecial('unsharp');
            newImg = imfilter(curImg,hSharp,'replicate');
        end
        applyImage(newImg,'锐化');
    end

    function laplaceEnhance(~,~)
        if ~hasImage(), return; end
        hLap = fspecial('laplacian',0.2);
        edgePart = imfilter(curImg,hLap,'replicate');
        newImg = clipUint8(double(curImg) - double(edgePart));
        applyImage(newImg,'拉普拉斯增强');
    end

    function embossImage(~,~)
        if ~hasImage(), return; end
        k = [-2 -1 0; -1 1 1; 0 1 2];
        g = toGray8(curImg);
        newImg = clipUint8(double(imfilter(g,k,'replicate')) + 128);
        applyImage(newImg,'浮雕效果');
    end

    function smoothSmall(~,~)
        if ~hasImage(), return; end
        newImg = imfilter(curImg,fspecial('average',[5 5]),'replicate');
        applyImage(newImg,'轻微平滑 5×5');
    end

%% ========================= 边缘与形态学 =========================
    function edgeDetect(~,~)
        if ~hasImage(), return; end
        methods = {'sobel','prewitt','roberts','canny','log'};
        m = methods{get(h.edgePop,'Value')};
        bw = edge(toGray8(curImg),m);
        applyImage(uint8(bw)*255,['边缘检测：',upper(m)]);
    end

    function overlayEdges(~,~)
        if ~hasImage(), return; end
        bw = edge(toGray8(curImg),'canny');
        rgb = ensureRGB(curImg);
        R = rgb(:,:,1); G = rgb(:,:,2); B = rgb(:,:,3);
        R(bw) = 255; G(bw) = 40; B(bw) = 40;
        applyImage(cat(3,R,G,B),'Canny 边缘叠加');
    end

    function gradientMagnitude(~,~)
        if ~hasImage(), return; end
        g = double(toGray8(curImg));
        hx = fspecial('sobel');
        hy = hx';
        gx = imfilter(g,hx,'replicate');
        gy = imfilter(g,hy,'replicate');
        mag = mat2gray(sqrt(gx.^2 + gy.^2));
        applyImage(im2uint8(mag),'梯度幅值');
    end

    function morphology(~,~)
        if ~hasImage(), return; end
        r = round(readNumber(h.morphRadiusEdit,3));
        r = max(1,min(30,r));
        se = makeDisk(r);
        g = toGray8(curImg);
        switch get(h.morphPop,'Value')
            case 1
                newImg = imdilate(g,se); msg = ['形态学膨胀 r=',num2str(r)];
            case 2
                newImg = imerode(g,se); msg = ['形态学腐蚀 r=',num2str(r)];
            case 3
                newImg = imopen(g,se); msg = ['形态学开运算 r=',num2str(r)];
            case 4
                newImg = imclose(g,se); msg = ['形态学闭运算 r=',num2str(r)];
            case 5
                newImg = imtophat(g,se); msg = ['形态学顶帽 r=',num2str(r)];
            otherwise
                newImg = imbothat(g,se); msg = ['形态学底帽 r=',num2str(r)];
        end
        applyImage(newImg,msg);
    end

    function se = makeDisk(r)
        try
            se = strel('disk',r);
        catch
            se = strel('disk',r,0);
        end
    end

    function detailBoost(~,~)
        if ~hasImage(), return; end
        blur = imfilter(curImg,fspecial('gaussian',[7 7],2),'replicate');
        newImg = clipUint8(double(curImg) + 1.2 * (double(curImg) - double(blur)));
        applyImage(newImg,'细节增强');
    end

    function contourExtract(~,~)
        if ~hasImage(), return; end
        g = toGray8(curImg);
        se = makeDisk(1);
        er = imerode(g,se);
        newImg = imsubtract(g,er);
        newImg = imadjust(newImg);
        applyImage(newImg,'轮廓提取');
    end

%% ========================= 阈值分割 =========================
    function thresholdSegment(~,~)
        if ~hasImage(), return; end
        gray = toGray8(curImg);
        if get(h.segMethodPop,'Value') == 1
            T = qtsu(gray);
            msg = ['Qtsu/Otsu 阈值分割，T=',num2str(T)];
        else
            answ = inputdlg({'请输入阈值（0~255）：'},'手动阈值分割',1,{'128'});
            if isempty(answ), setStatus('手动阈值分割已取消。'); return; end
            T = str2double(answ{1});
            if isnan(T) || T < 0 || T > 255
                warndlg('阈值必须在 0~255 之间。','提示'); return;
            end
            msg = ['手动阈值分割，T=',num2str(T)];
        end
        mask = gray >= T;
        if get(h.invertMaskChk,'Value') == 1
            mask = ~mask;
            msg = [msg,'，反选'];
        end
        if get(h.rbColorKeep,'Value') == 1
            rgb = ensureRGB(curImg);
            mask3 = repmat(mask,[1 1 3]);
            rgb(~mask3) = 0;
            newImg = rgb;
            msg = [msg,'，彩色前景'];
        else
            newImg = uint8(mask) * 255;
            msg = [msg,'，二值图'];
        end
        applyImage(newImg,msg);
    end

    function hsvSegment(~,~)
        if ~hasImage(), return; end
        rgb = ensureRGB(curImg);
        hsvImg = rgb2hsv(rgb);
        hMin = readNumber(h.hMinEdit,0);
        hMax = readNumber(h.hMaxEdit,1);
        hMin = max(0,min(1,hMin));
        hMax = max(0,min(1,hMax));
        H = hsvImg(:,:,1); S = hsvImg(:,:,2); V = hsvImg(:,:,3);
        if hMin <= hMax
            mask = H >= hMin & H <= hMax;
        else
            mask = H >= hMin | H <= hMax;
        end
        mask = mask & S > 0.18 & V > 0.12;
        if get(h.invertMaskChk,'Value') == 1
            mask = ~mask;
        end
        rgb(repmat(~mask,[1 1 3])) = 0;
        applyImage(rgb,['HSV 颜色分割 H=[',num2str(hMin),'，',num2str(hMax),']']);
    end

    function brightRegionSegment(~,~)
        if ~hasImage(), return; end
        g = toGray8(curImg);
        T = qtsu(g);
        mask = g >= T;
        rgb = ensureRGB(curImg);
        rgb(repmat(~mask,[1 1 3])) = 0;
        applyImage(rgb,['保留亮区，T=',num2str(T)]);
    end

    function darkRegionSegment(~,~)
        if ~hasImage(), return; end
        g = toGray8(curImg);
        T = qtsu(g);
        mask = g < T;
        rgb = ensureRGB(curImg);
        rgb(repmat(~mask,[1 1 3])) = 0;
        applyImage(rgb,['保留暗区，T=',num2str(T)]);
    end

%% ========================= 分析与弹窗 =========================
    function showHistogram(~,~)
        if ~hasImage(), return; end
        figure('Name','直方图','NumberTitle','off','Color','w');
        if size(curImg,3)==3
            names = {'R 通道','G 通道','B 通道'};
            colors = {[0.85 0.20 0.20],[0.15 0.62 0.25],[0.15 0.35 0.85]};
            for k = 1:3
                subplot(3,1,k);
                cnt = imhist(curImg(:,:,k));
                bar(0:255,cnt,1,'FaceColor',colors{k},'EdgeColor','none');
                xlim([0 255]); grid on; title(names{k});
            end
        else
            imhist(curImg); title('灰度直方图'); grid on;
        end
        addLog('显示完整直方图');
    end

    function showChannels(~,~)
        if ~hasImage(), return; end
        figure('Name','通道查看','NumberTitle','off','Color','w');
        if size(curImg,3)==3
            subplot(2,2,1); imshow(curImg); title('原图');
            subplot(2,2,2); imshow(curImg(:,:,1)); title('R 通道');
            subplot(2,2,3); imshow(curImg(:,:,2)); title('G 通道');
            subplot(2,2,4); imshow(curImg(:,:,3)); title('B 通道');
        else
            imshow(curImg); title('灰度图');
        end
        addLog('显示通道');
    end

    function showDifference(~,~)
        if ~hasImage(), return; end
        A = ensureRGB(origImg);
        B = ensureRGB(curImg);
        A = imresize(A,[size(B,1) size(B,2)]);
        D = imabsdiff(A,B);
        figure('Name','与原图差异','NumberTitle','off','Color','w');
        imshow(D); title('abs(原图 - 当前结果)');
        addLog('显示差异图');
    end

    function regionStats(~,~)
        if ~hasImage(), return; end
        g = toGray8(curImg);
        bw = imbinarizeCompat(g);
        stats = regionprops(bw,'Area','Perimeter','Centroid','BoundingBox');
        n = numel(stats);
        if n == 0
            msgbox('没有检测到连通区域。','区域统计'); return;
        end
        areas = [stats.Area];
        perims = [stats.Perimeter];
        [maxArea,idx] = max(areas);
        info = {['连通区域数：',num2str(n)], ...
                ['总面积：',num2str(sum(areas))], ...
                ['最大区域面积：',num2str(maxArea)], ...
                ['平均面积：',num2str(mean(areas),'%.2f')], ...
                ['平均周长：',num2str(mean(perims),'%.2f')]};
        figure('Name','二值区域统计','NumberTitle','off','Color','w');
        imshow(bw); title('连通区域统计'); hold on;
        rectangle('Position',stats(idx).BoundingBox,'EdgeColor','r','LineWidth',1.5);
        plot(stats(idx).Centroid(1),stats(idx).Centroid(2),'r+','MarkerSize',12,'LineWidth',1.5);
        msgbox(info,'区域统计');
        addLog('二值区域统计');
    end

    function bw = imbinarizeCompat(g)
        if islogical(g)
            bw = g;
        elseif exist('imbinarize','file') == 2
            bw = imbinarize(g);
        else
            bw = g > qtsu(g);
        end
    end

    function popResult(~,~)
        if ~hasImage(), return; end
        figure('Name','处理结果','NumberTitle','off','Color','w');
        imshow(curImg); title('处理结果');
        addLog('弹出结果窗口');
    end

    function popCompare(~,~)
        if ~hasImage(), return; end
        C = makeCompareImage();
        figure('Name','原图 / 结果并排预览','NumberTitle','off','Color','w');
        imshow(C); title('左：原图    右：处理结果');
        addLog('并排预览');
    end

    function exportMask(~,~)
        if ~hasImage(), return; end
        g = toGray8(curImg);
        bw = imbinarizeCompat(g);
        [f,p] = uiputfile({'*.png','PNG 掩膜'},'导出二值掩膜','mask.png');
        if isequal(f,0), return; end
        imwrite(uint8(bw)*255,fullfile(p,f));
        addLog(['导出掩膜：',f]);
        setStatus(['已导出掩膜：',fullfile(p,f)]);
    end

    function clearLog(~,~)
        set(h.logList,'String',{'等待操作...'},'Value',1);
        setStatus('操作记录已清空。');
    end

end
