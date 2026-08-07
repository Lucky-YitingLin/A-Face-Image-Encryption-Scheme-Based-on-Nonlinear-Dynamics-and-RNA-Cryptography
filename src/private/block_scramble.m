function output = block_scramble(input, seeds, blockSize, direction)
%BLOCK_SCRAMBLE Reversibly permute, orient, invert, and recolor B-by-B blocks.
%   Four seeds derived from S1/S2 generate a block permutation, one of six
%   orientation choices, a polarity choice, and an RGB ordering per block.
%   The controls use each block's linear index, avoiding the i*j collisions
%   in the original nested-loop implementation.

[height, width, channels] = size(input);
if channels ~= 3 || mod(height, blockSize) ~= 0 || mod(width, blockSize) ~= 0
    error('block_scramble:InvalidImage', 'input must be divisible RGB blocks.');
end

blockRows = height / blockSize;
blockColumns = width / blockSize;
numberOfBlocks = blockRows * blockColumns;
[permutation, orientations, polarities, colorOrders] = ...
    make_block_controls(seeds, numberOfBlocks);
blocks = image_to_blocks(input, blockSize, blockRows, blockColumns);

switch direction
    case 'encrypt'
        % Reordering by a true permutation avoids duplicate random targets.
        blocks = blocks(:, :, :, permutation);
        for index = 1:numberOfBlocks
            block = apply_orientation(blocks(:, :, :, index), orientations(index), 'encrypt');
            block = apply_polarity(block, polarities(index));
            blocks(:, :, :, index) = apply_color_order(block, colorOrders(index), 'encrypt');
        end
    case 'decrypt'
        for index = 1:numberOfBlocks
            block = apply_color_order(blocks(:, :, :, index), colorOrders(index), 'decrypt');
            block = apply_polarity(block, polarities(index));
            blocks(:, :, :, index) = apply_orientation(block, orientations(index), 'decrypt');
        end
        restoredBlocks = zeros(size(blocks), 'uint8');
        restoredBlocks(:, :, :, permutation) = blocks;
        blocks = restoredBlocks;
    otherwise
        error('block_scramble:InvalidDirection', 'direction must be encrypt or decrypt.');
end

output = blocks_to_image(blocks, height, width, blockSize, blockRows, blockColumns);
end

function [permutation, orientations, polarities, colorOrders] = make_block_controls(seeds, count)
%MAKE_BLOCK_CONTROLS Generate deterministic controls without leaking RNG state.

if numel(seeds) ~= 4
    error('block_scramble:InvalidSeeds', 'Exactly four chaotic block seeds are required.');
end
savedState = rng;
cleanup = onCleanup(@() rng(savedState)); %#ok<NASGU>

rng(seed_to_uint32(seeds(1)), 'twister');
permutation = randperm(count);
rng(seed_to_uint32(seeds(2)), 'twister');
orientations = randi([0, 5], 1, count);
rng(seed_to_uint32(seeds(3)), 'twister');
polarities = randi([0, 1], 1, count);
rng(seed_to_uint32(seeds(4)), 'twister');
colorOrders = randi([0, 5], 1, count);
end

function seed = seed_to_uint32(value)
%SEED_TO_UINT32 Map a real chaotic value into MATLAB's valid RNG range.

if ~isfinite(value)
    error('block_scramble:InvalidSeed', 'Chaotic block seeds must be finite.');
end
seed = mod(floor(abs(double(value)) * 1e12), 2^32 - 1);
end

function blocks = image_to_blocks(image, blockSize, blockRows, blockColumns)
%IMAGE_TO_BLOCKS Store blocks in conventional row-major order.

blocks = zeros(blockSize, blockSize, 3, blockRows * blockColumns, 'uint8');
index = 1;
for blockRow = 1:blockRows
    rows = (blockRow - 1) * blockSize + (1:blockSize);
    for blockColumn = 1:blockColumns
        columns = (blockColumn - 1) * blockSize + (1:blockSize);
        blocks(:, :, :, index) = image(rows, columns, :);
        index = index + 1;
    end
end
end

function image = blocks_to_image(blocks, height, width, blockSize, blockRows, blockColumns)
%BLOCKS_TO_IMAGE Reassemble row-major blocks into an RGB image.

image = zeros(height, width, 3, 'uint8');
index = 1;
for blockRow = 1:blockRows
    rows = (blockRow - 1) * blockSize + (1:blockSize);
    for blockColumn = 1:blockColumns
        columns = (blockColumn - 1) * blockSize + (1:blockSize);
        image(rows, columns, :) = blocks(:, :, :, index);
        index = index + 1;
    end
end
end

function block = apply_orientation(block, code, direction)
%APPLY_ORIENTATION Perform one rotation/flip, or its exact inverse.

if strcmp(direction, 'decrypt')
    inverseCodes = [0, 3, 2, 1, 4, 5];
    code = inverseCodes(code + 1);
end
switch code
    case 0
        % Identity operation.
    case 1
        block = rot90(block, -1);
    case 2
        block = rot90(block, 2);
    case 3
        block = rot90(block, 1);
    case 4
        block = fliplr(block);
    case 5
        block = flipud(block);
    otherwise
        error('block_scramble:InvalidOrientation', 'Orientation code must be in [0, 5].');
end
end

function block = apply_polarity(block, bit)
%APPLY_POLARITY Apply the self-inverse negative-positive block transform.

if bit == 1
    block = bitxor(block, uint8(1));
else
    block = uint8(255) - block;
end
end

function block = apply_color_order(block, code, direction)
%APPLY_COLOR_ORDER Reorder RGB planes using the six permutations from the paper.

orders = {[1, 2, 3], [1, 3, 2], [2, 1, 3], [3, 2, 1], [3, 1, 2], [2, 3, 1]};
if code < 0 || code > 5
    error('block_scramble:InvalidColorOrder', 'Color-order code must be in [0, 5].');
end
order = orders{code + 1};
if strcmp(direction, 'decrypt')
    inverseOrder = zeros(1, 3);
    inverseOrder(order) = 1:3;
    order = inverseOrder;
end
block = block(:, :, order);
end
