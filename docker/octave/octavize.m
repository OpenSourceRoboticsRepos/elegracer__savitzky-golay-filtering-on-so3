function out = octavize(src)
% Translate the MATLAB-only constructs of SavitzkyGolaySO3.m into Octave at run time
% (the upstream file itself is never modified):
%  * set(groot,'default...Interpreter') -> Octave root defaults that exist
%  * ambiguous abbreviated property 'rend' -> 'renderer' (Octave also has 'renderermode')
%  * RGBA line colour [0 0.4470 0.7410 0.6] (MATLAB-only alpha) -> same colour blended on white
%  * graphics-handle dot notation (h.Prop = v, h.Prop(k) = v, reads of h.Prop) -> set/get
lines = strsplit(src, "\n");
for i = 1:numel(lines)
  L = lines{i};
  if ~isempty(strfind(L, 'set(groot'))
    L = "set(0,'defaulttextinterpreter','latex'); set(0,'defaultaxesticklabelinterpreter','latex');";
  else
    % h.Prop(k) = v;
    tok = regexp(L, '^(\s*)(\w+)\.([A-Z]\w*)\((\d+)\)\s*=\s*(.*);\s*$', 'tokens', 'once');
    if ~isempty(tok)
      L = sprintf("%ssetel(%s,'%s',%s,%s);", tok{1}, tok{2}, tok{3}, tok{4}, readprops(tok{5}));
    else
      % h.Prop = v;
      tok = regexp(L, '^(\s*)(\w+)\.([A-Z]\w*)\s*=\s*(.*);\s*$', 'tokens', 'once');
      if ~isempty(tok)
        L = sprintf("%sset(%s,'%s',%s);", tok{1}, tok{2}, tok{3}, readprops(tok{4}));
      else
        L = readprops(L);
      end
    end
  end
  L = strrep(L, "'rend',", "'renderer',");
  L = strrep(L, "[0 0.4470 0.7410 0.6]", "[0.4 0.6682 0.8446]");
  lines{i} = L;
end
out = strjoin(lines, "\n");
end

function s = readprops(s)
% h.Prop or h(k).Prop (read access) -> get(h,'Prop'); Octave allows get(...)(k) chaining
% (two passes: Octave drops unmatched optional groups from the token list)
s = regexprep(s, '(\<[A-Za-z]\w*\(\d+\))\.([A-Z]\w*)', 'get($1,''$2'')');
s = regexprep(s, '(\<[A-Za-z]\w*)\.([A-Z]\w*)', 'get($1,''$2'')');
end
