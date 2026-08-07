function output = rna_transform(input, sequences, direction)
%RNA_TRANSFORM Apply or invert dynamic RNA coding for one grayscale channel.
%   S3 selects RNA encoding rules and the chaotic key image, S4 selects one
%   of six base operations, and S5 selects decoding rules. Symbols are stored
%   as values 0..3 for A, C, G, and U, eliminating slow character matrices.

[height, width] = size(input);
pixelCount = height * width;
requiredFields = {'s3', 's4', 's5'};
if ~isstruct(sequences) || ~all(isfield(sequences, requiredFields)) || ...
        numel(sequences.s3) < 2 * pixelCount || ...
        numel(sequences.s4) < 4 * pixelCount || numel(sequences.s5) < pixelCount
    error('rna_transform:ShortSequence', 'S3, S4, and S5 are too short for RNA processing.');
end

encodeRules = reshape(sequence_to_range(sequences.s3(1:pixelCount), 8) + 1, height, width);
keyBytes = reshape(sequence_to_range( ...
    sequences.s3(pixelCount + 1:2 * pixelCount), 256), height, width);
operationCodes = reshape(sequence_to_range(sequences.s4(1:4 * pixelCount), 6) + 1, ...
    height, 4 * width);
decodeRules = reshape(sequence_to_range(sequences.s5(1:pixelCount), 8) + 1, height, width);
keySymbols = dynamic_encode(uint8(keyBytes), encodeRules);

switch direction
    case 'encrypt'
        imageSymbols = dynamic_encode(input, encodeRules);
        outputSymbols = apply_rna_operations(imageSymbols, keySymbols, operationCodes, 'forward');
        output = dynamic_decode(outputSymbols, decodeRules);
    case 'decrypt'
        cipherSymbols = dynamic_encode(input, decodeRules);
        outputSymbols = apply_rna_operations(cipherSymbols, keySymbols, operationCodes, 'inverse');
        output = dynamic_decode(outputSymbols, encodeRules);
    otherwise
        error('rna_transform:InvalidDirection', 'direction must be encrypt or decrypt.');
end
end

function values = sequence_to_range(sequence, range)
%SEQUENCE_TO_RANGE Normalize a chaotic sequence into a finite integer range.

fraction = abs(double(sequence)) - floor(abs(double(sequence)));
values = mod(floor(fraction * 1e15), range);
end

function symbols = dynamic_encode(values, rules)
%DYNAMIC_ENCODE Expand four two-bit groups of every byte into RNA symbols.

[height, width] = size(values);
bitPairs = zeros(height, 4 * width, 'uint8');
bitPairs(:, 1:4:end) = bitshift(values, -6);
bitPairs(:, 2:4:end) = bitand(bitshift(values, -4), uint8(3));
bitPairs(:, 3:4:end) = bitand(bitshift(values, -2), uint8(3));
bitPairs(:, 4:4:end) = bitand(values, uint8(3));

encodingMap = uint8([ ...
    0, 0, 3, 3, 1, 1, 2, 2; ...
    1, 2, 1, 2, 0, 3, 0, 3; ...
    2, 1, 2, 1, 3, 0, 3, 0; ...
    3, 3, 0, 0, 2, 2, 1, 1]);
expandedRules = repelem(rules, 1, 4);
indices = double(bitPairs) + 1 + 4 * (double(expandedRules) - 1);
symbols = encodingMap(indices);
end

function values = dynamic_decode(symbols, rules)
%DYNAMIC_DECODE Collapse four RNA symbols back into each uint8 pixel.

[height, expandedWidth] = size(symbols);
width = expandedWidth / 4;
if floor(width) ~= width
    error('rna_transform:InvalidSymbolMatrix', 'RNA symbol width must be divisible by four.');
end

encodingMap = uint8([ ...
    0, 0, 3, 3, 1, 1, 2, 2; ...
    1, 2, 1, 2, 0, 3, 0, 3; ...
    2, 1, 2, 1, 3, 0, 3, 0; ...
    3, 3, 0, 0, 2, 2, 1, 1]);
decodingMap = zeros(4, 8, 'uint8');
for rule = 1:8
    for pair = 0:3
        symbol = encodingMap(pair + 1, rule);
        decodingMap(symbol + 1, rule) = pair;
    end
end

expandedRules = repelem(rules, 1, 4);
indices = double(symbols) + 1 + 4 * (double(expandedRules) - 1);
bitPairs = decodingMap(indices);
values = uint8(64 * double(bitPairs(:, 1:4:end)) + ...
    16 * double(bitPairs(:, 2:4:end)) + 4 * double(bitPairs(:, 3:4:end)) + ...
    double(bitPairs(:, 4:4:end)));
if ~isequal(size(values), [height, width])
    error('rna_transform:DecodeFailure', 'RNA decoding produced an unexpected matrix size.');
end
end

function output = apply_rna_operations(left, right, operationCodes, mode)
%APPLY_RNA_OPERATIONS Perform the six paper tables or their left-operand inverse.

tables = rna_operation_tables();
indices = double(left) + 1 + 4 * double(right) + 16 * (double(operationCodes) - 1);
if strcmp(mode, 'forward')
    output = tables(indices);
elseif strcmp(mode, 'inverse')
    inverseTables = zeros(4, 4, 6, 'uint8');
    for operation = 1:6
        for lhs = 0:3
            for rhs = 0:3
                cipherSymbol = tables(lhs + 1, rhs + 1, operation);
                inverseTables(cipherSymbol + 1, rhs + 1, operation) = lhs;
            end
        end
    end
    output = inverseTables(indices);
else
    error('rna_transform:InvalidMode', 'mode must be forward or inverse.');
end
end

function tables = rna_operation_tables()
%RNA_OPERATION_TABLES Return A/C/G/U operation tables in numeric form.
%   Dimensions are [leftSymbol, rightSymbol, operation], with operation order
%   add, subtract, add-complement, subtract-complement, XOR, and XNOR.

tables = zeros(4, 4, 6, 'uint8');
tables(:, :, 1) = uint8([0, 1, 2, 3; 1, 0, 3, 2; 2, 3, 1, 0; 3, 2, 0, 1]);
tables(:, :, 2) = uint8([0, 1, 3, 2; 1, 0, 2, 3; 2, 3, 0, 1; 3, 2, 1, 0]);
tables(:, :, 3) = uint8([3, 2, 1, 0; 2, 3, 0, 1; 1, 0, 2, 3; 0, 1, 3, 2]);
tables(:, :, 4) = uint8([3, 2, 0, 1; 2, 3, 1, 0; 1, 0, 2, 2; 0, 1, 3, 3]);
tables(:, :, 5) = uint8([0, 1, 2, 3; 1, 0, 3, 2; 2, 3, 0, 1; 3, 2, 1, 0]);
tables(:, :, 6) = uint8([3, 2, 1, 0; 2, 3, 0, 1; 1, 0, 3, 2; 0, 1, 2, 3]);
end
