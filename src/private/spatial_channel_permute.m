function output = spatial_channel_permute(input, sequence, direction)
%SPATIAL_CHANNEL_PERMUTE Apply or undo the per-pixel RGB permutation.
%   At each pixel, three S1 values are sorted to form a permutation of the
%   RGB planes. The inverse branch writes each encrypted plane back to its
%   original channel, rather than attempting to re-sort an inverse sequence.

[height, width, ~] = size(input);
pixelCount = height * width;
if numel(sequence) < 3 * pixelCount
    error('spatial_channel_permute:ShortSequence', 'S1 is too short for this image.');
end

sequenceCube = reshape(sequence(1:3 * pixelCount), height, width, 3);
[~, order] = sort(sequenceCube, 3);
order = reshape(order, pixelCount, 3);
inputPixels = reshape(input, pixelCount, 3);
outputPixels = zeros(pixelCount, 3, 'uint8');
rowIndex = (1:pixelCount).';

switch direction
    case 'encrypt'
        for channel = 1:3
            locations = sub2ind([pixelCount, 3], rowIndex, order(:, channel));
            outputPixels(:, channel) = inputPixels(locations);
        end
    case 'decrypt'
        for channel = 1:3
            locations = sub2ind([pixelCount, 3], rowIndex, order(:, channel));
            outputPixels(locations) = inputPixels(:, channel);
        end
    otherwise
        error('spatial_channel_permute:InvalidDirection', 'direction must be encrypt or decrypt.');
end

output = reshape(outputPixels, height, width, 3);
end
