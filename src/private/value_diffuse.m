function output = value_diffuse(input, sequence, direction)
%VALUE_DIFFUSE Apply the modulus-256 feedback substitution from Section 3.2.4.
%   The scan order follows the historical MATLAB implementation: vertically
%   within each column, then across columns, then across RGB channels. The
%   decryption branch uses ciphertext predecessors and recovers the blue
%   terminal pixel before resolving the red initial-pixel feedback.

[height, width, channels] = size(input);
if channels ~= 3 || numel(sequence) < 3 * height * width
    error('value_diffuse:InvalidInput', 'An RGB image and 3HW S1 values are required.');
end

mask = sequence_to_range(sequence(1:3 * height * width), 256);
mask = reshape(mask, height, width, 3);
output = zeros(size(input), 'uint8');

switch direction
    case 'encrypt'
        for channel = 1:3
            for column = 1:width
                for row = 1:height
                    if row == 1 && column == 1 && channel == 1
                        predecessor = input(height, width, 3);
                    elseif row == 1 && column == 1
                        predecessor = output(height, width, channel - 1);
                    elseif row == 1
                        predecessor = output(1, column - 1, channel);
                    else
                        predecessor = output(row - 1, column, channel);
                    end
                    output(row, column, channel) = modular_add( ...
                        input(row, column, channel), predecessor, mask(row, column, channel));
                end
            end
        end
    case 'decrypt'
        for channel = 3:-1:1
            for column = width:-1:1
                for row = height:-1:1
                    if row == 1 && column == 1 && channel == 1
                        predecessor = output(height, width, 3);
                    elseif row == 1 && column == 1
                        predecessor = input(height, width, channel - 1);
                    elseif row == 1
                        predecessor = input(1, column - 1, channel);
                    else
                        predecessor = input(row - 1, column, channel);
                    end
                    output(row, column, channel) = modular_subtract( ...
                        input(row, column, channel), predecessor, mask(row, column, channel));
                end
            end
        end
    otherwise
        error('value_diffuse:InvalidDirection', 'direction must be encrypt or decrypt.');
end
end

function values = sequence_to_range(sequence, range)
%SEQUENCE_TO_RANGE Convert a real chaotic sequence into integers [0, range-1].

fraction = abs(double(sequence)) - floor(abs(double(sequence)));
values = mod(floor(fraction * 1e15), range);
end

function value = modular_add(left, middle, right)
%MODULAR_ADD Sum three byte values modulo 256 without uint8 saturation.

value = uint8(mod(double(left) + double(middle) + double(right), 256));
end

function value = modular_subtract(left, middle, right)
%MODULAR_SUBTRACT Subtract two byte values modulo 256.

value = uint8(mod(double(left) - double(middle) - double(right), 256));
end
