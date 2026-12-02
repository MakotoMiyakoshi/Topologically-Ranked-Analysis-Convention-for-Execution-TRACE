function writeText(path, value)
% Write UTF-8 text and check for incomplete output.
[file, message] = fopen(path, 'w', 'n', 'UTF-8');
assert(file > 0, '%s', message);
count = fprintf(file, '%s', value);
status = fclose(file);
assert(count >= strlength(string(value)) && status == 0, 'Cannot write %s.', path);
end
