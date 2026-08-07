function output = chaotic_plane_permute(input, sequence, direction)
%CHAOTIC_PLANE_PERMUTE Apply the S2-controlled single-plane coordinate map.
%   The map follows Equations (31)-(33): independently sorted row and column
%   vectors form one cyclic shift map per color plane. Decryption explicitly
%   reverses the coordinate assignment, which fixes the non-inverse branch in
%   the historical prototype.

[height, width, ~] = size(input);
requiredLength = 3 * height + 3 * width;
if numel(sequence) < requiredLength
    error('chaotic_plane_permute:ShortSequence', 'S2 is too short for this image.');
end

maps = build_shift_maps(sequence, height, width);
output = zeros(size(input), 'uint8');

for channel = 1:3
    for controlColumn = 1:width
        rowOffset = maps(1, controlColumn, channel);
        for sourceRow = 1:height
            sourceColumn = maps(sourceRow, controlColumn, channel);
            targetRow = mod(sourceRow - rowOffset - 1, height) + 1;
            targetColumn = maps(targetRow, controlColumn, channel);
            if strcmp(direction, 'encrypt')
                output(targetRow, targetColumn, channel) = input(sourceRow, sourceColumn, channel);
            elseif strcmp(direction, 'decrypt')
                output(sourceRow, sourceColumn, channel) = input(targetRow, targetColumn, channel);
            else
                error('chaotic_plane_permute:InvalidDirection', ...
                    'direction must be encrypt or decrypt.');
            end
        end
    end
end
end

function maps = build_shift_maps(sequence, height, width)
%BUILD_SHIFT_MAPS Convert six sorted chaotic vectors into three H-by-W maps.

maps = zeros(height, width, 3);
offset = 0;
for channel = 1:3
    rowValues = sequence(offset + 1:offset + height);
    offset = offset + height;
    columnValues = sequence(offset + 1:offset + width);
    offset = offset + width;
    [~, rowOrder] = sort(rowValues);
    [~, columnOrder] = sort(columnValues);

    for row = 1:height
        shiftedColumns = mod((1:width) + rowOrder(row) - 2, width) + 1;
        maps(row, :, channel) = columnOrder(shiftedColumns);
    end
end
end
