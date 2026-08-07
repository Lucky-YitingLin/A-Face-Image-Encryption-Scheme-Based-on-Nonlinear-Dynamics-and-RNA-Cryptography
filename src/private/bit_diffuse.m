function output = bit_diffuse(input, sequence, direction)
%BIT_DIFFUSE Apply the final S5-driven permutation and bit-feedback layer.
%   Sorting S5 supplies a genuine permutation. The paper's direct modulo map
%   can contain duplicate indices and is therefore not reversible; this
%   correction preserves the intended chaotic ordering while enabling a testable
%   decryption path.

[height, width, channels] = size(input);
pixelCount = height * width;
if channels ~= 3 || numel(sequence) < 8 * pixelCount
    error('bit_diffuse:InvalidInput', 'An RGB image and at least 8HW S5 values are required.');
end

[~, permutation] = sort(sequence(1:pixelCount));
keyBits = reshape(sequence_to_range(sequence(1:8 * pixelCount), 2), 8, pixelCount);
output = zeros(size(input), 'uint8');
for channel = 1:3
    values = reshape(input(:, :, channel), 1, pixelCount);
    if strcmp(direction, 'encrypt')
        permuted = values(permutation);
        diffused = diffuse_vector_bits(permuted, keyBits, 'encrypt');
        values(permutation) = diffused;
    elseif strcmp(direction, 'decrypt')
        permutedCipher = values(permutation);
        recovered = diffuse_vector_bits(permutedCipher, keyBits, 'decrypt');
        values(permutation) = recovered;
    else
        error('bit_diffuse:InvalidDirection', 'direction must be encrypt or decrypt.');
    end
    output(:, :, channel) = reshape(values, height, width);
end
end

function values = sequence_to_range(sequence, range)
%SEQUENCE_TO_RANGE Extract reproducible low-order integers from real values.

fraction = abs(double(sequence)) - floor(abs(double(sequence)));
values = uint8(mod(floor(fraction * 1e15), range));
end

function outputValues = diffuse_vector_bits(inputValues, keyBits, direction)
%DIFFUSE_VECTOR_BITS Execute the circular XOR recurrence and per-plane shifts.

count = numel(inputValues);
inputBits = zeros(8, count, 'uint8');
for plane = 1:8
    inputBits(plane, :) = bitget(uint8(inputValues), 9 - plane);
end
shifts = mod(sum(double(keyBits), 2), count);

if strcmp(direction, 'encrypt')
    outputBits = zeros(8, count, 'uint8');
    for plane = 1:8
        outputBits(plane, 1) = bitxor(inputBits(plane, 1), ...
            bitxor(inputBits(plane, count), keyBits(plane, 1)));
        for index = 2:count
            outputBits(plane, index) = bitxor(inputBits(plane, index), ...
                bitxor(outputBits(plane, index - 1), keyBits(plane, index)));
        end
        outputBits(plane, :) = circshift(outputBits(plane, :), [0, shifts(plane)]);
    end
elseif strcmp(direction, 'decrypt')
    outputBits = zeros(8, count, 'uint8');
    for plane = 1:8
        cipherBits = circshift(inputBits(plane, :), [0, -shifts(plane)]);
        for index = 2:count
            outputBits(plane, index) = bitxor(cipherBits(index), ...
                bitxor(cipherBits(index - 1), keyBits(plane, index)));
        end
        outputBits(plane, 1) = bitxor(cipherBits(1), ...
            bitxor(outputBits(plane, count), keyBits(plane, 1)));
    end
else
    error('bit_diffuse:InvalidDirection', 'direction must be encrypt or decrypt.');
end

weights = 2 .^ (7:-1:0);
outputValues = uint8(sum(double(outputBits) .* weights.', 1));
end
