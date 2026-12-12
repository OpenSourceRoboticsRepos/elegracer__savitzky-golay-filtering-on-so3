function setel(h, prop, k, v)
% Octave shim for MATLAB "h.Prop(k) = v" on graphics handles.
p = get(h, prop); p(k) = v; set(h, prop, p);
end
