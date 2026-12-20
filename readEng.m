function [t, F, header] = readEng(filename)
fid = fopen(filename);
t = 0; F = 0; header = '';
while ~feof(fid)
    raw = fgetl(fid);
    if ~ischar(raw), break; end   % stop at the true end of the file
    line = strtrim(raw);
    if isempty(line) || line(1) == ';'
        continue            % skip comments and blank lines
    end
    if isempty(header)
        header = line;      % first real line is the header
    else
        vals = sscanf(line, '%f');
        t(end+1) = vals(1);
        F(end+1) = vals(2);
    end
end
fclose(fid);
[t, idx] = unique(t);  F = F(idx);   % remove a repeated t = 0
end