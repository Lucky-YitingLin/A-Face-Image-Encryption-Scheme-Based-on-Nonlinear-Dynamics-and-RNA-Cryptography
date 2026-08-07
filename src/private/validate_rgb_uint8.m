function image = validate_rgb_uint8(image, blockSize, argumentName)
%VALIDATE_RGB_UINT8 Enforce the image contract used by every cipher stage.
%   The published block transform is reversible only when both image axes are
%   exact multiples of the block size. Rejecting incompatible inputs avoids
%   the lossy zero-padding behavior present in the historical script.

if ~(isnumeric(image) || islogical(image)) || ndims(image) ~= 3 || size(image, 3) ~= 3
    error('validate_rgb_uint8:InvalidImage', ...
        '%s must be an H-by-W-by-3 RGB array.', argumentName);
end
if ~isscalar(blockSize) || blockSize < 2 || floor(blockSize) ~= blockSize
    error('validate_rgb_uint8:InvalidBlockSize', ...
        'blockSize must be an integer greater than or equal to 2.');
end
if mod(size(image, 1), blockSize) ~= 0 || mod(size(image, 2), blockSize) ~= 0
    error('validate_rgb_uint8:IncompatibleSize', ...
        ['%s dimensions must be multiples of blockSize (%d). Crop or pad ', ...
         'the face ROI before encryption.'], argumentName, blockSize);
end
if ~isa(image, 'uint8')
    if any(~isfinite(image(:))) || any(image(:) < 0) || any(image(:) > 255) || ...
            any(image(:) ~= floor(image(:)))
        error('validate_rgb_uint8:InvalidRange', ...
            '%s must contain integer values in the range [0, 255].', argumentName);
    end
    image = uint8(image);
end
end
