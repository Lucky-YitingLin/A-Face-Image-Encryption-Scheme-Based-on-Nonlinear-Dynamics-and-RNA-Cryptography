function digestHex = sha256_image(image)
%SHA256_IMAGE Return the SHA-256 digest of an image's MATLAB byte stream.
%   MATLAB stores each color plane in column-major order. Hashing image(:)
%   makes that serialization explicit and keeps the key schedule reproducible.

if ~usejava('jvm')
    error('sha256_image:JavaUnavailable', ...
        'A Java-enabled MATLAB installation is required for SHA-256 hashing.');
end

messageDigest = java.security.MessageDigest.getInstance('SHA-256');
messageDigest.update(image(:));
digestBytes = typecast(messageDigest.digest(), 'uint8');
digestHex = lower(reshape(dec2hex(digestBytes, 2).', 1, []));
end
