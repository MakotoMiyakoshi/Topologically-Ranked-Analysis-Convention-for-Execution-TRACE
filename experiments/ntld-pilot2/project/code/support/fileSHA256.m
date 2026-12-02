function hash = fileSHA256(path)
% Return the lowercase hexadecimal SHA-256 digest of a file's bytes.
file = fopen(path, 'rb');
assert(file > 0, 'Cannot open %s.', path);
bytes = fread(file, Inf, '*uint8');
assert(fclose(file) == 0);
digest = java.security.MessageDigest.getInstance('SHA-256');
if ~isempty(bytes)
    digest.update(typecast(bytes, 'int8'));
end
hash = lower(reshape(dec2hex(typecast(digest.digest(), 'uint8'), 2)', 1, []));
end
