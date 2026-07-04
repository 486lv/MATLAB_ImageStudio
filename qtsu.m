function [T, level] = qtsu(I)
%QTSU  Otsu 最大类间方差阈值分割
%   T = QTSU(I) 返回 0~255 的整数阈值；[T,LEVEL] 同时返回 0~1 阈值。

    if nargin < 1 || isempty(I)
        error('qtsu:EmptyInput','输入图像不能为空。');
    end

    if ndims(I) == 3
        I = 0.2989 * double(I(:,:,1)) + ...
            0.5870 * double(I(:,:,2)) + ...
            0.1140 * double(I(:,:,3));
    else
        I = double(I);
    end

    if max(I(:)) <= 1
        I = I * 255;
    end
    I = round(I);
    I(I < 0) = 0;
    I(I > 255) = 255;

    % 灰度直方图
    counts = accumarray(I(:) + 1, 1, [256 1], @sum, 0);
    total = sum(counts);
    if total == 0
        T = 0;
        level = 0;
        return;
    end

    p = counts / total;
    gray = (0:255)';
    omega = cumsum(p);              % 背景概率
    mu = cumsum(gray .* p);         % 背景一阶矩
    muT = mu(end);                  % 全局均值

    sigmaB = (muT .* omega - mu).^2 ./ (omega .* (1 - omega) + eps);
    [~, idx] = max(sigmaB);

    T = idx - 1;
    level = T / 255;
end
