program PlayerKeyUpcaseByteProbe;
var
	output: text;
	value: integer;
begin
	Assign(output, 'KEYUPC.OUT');
	Rewrite(output);
	for value := 0 to 255 do
		WriteLn(output, value, ' ', Ord(UpCase(Chr(value))));
	Close(output);
end.
