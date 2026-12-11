program MathHelperProbe;
uses GameVars, Game;
var
	output: text;
	a, b: integer;
begin
	Assign(output, 'MATHPRB.OUT');
	Rewrite(output);
	WriteLn(output, 'S_ZERO ', Signum(0));
	WriteLn(output, 'S_POS ', Signum(1));
	WriteLn(output, 'S_NEG ', Signum(-1));
	WriteLn(output, 'S_MAX ', Signum(32767));
	WriteLn(output, 'S_MIN ', Signum(-32768));
	a := 32767;
	b := -1;
	WriteLn(output, 'S_WRAP_NEG ', Signum(a - b));
	a := -32768;
	b := 1;
	WriteLn(output, 'S_WRAP_POS ', Signum(a - b));
	WriteLn(output, 'D_NORMAL ', Difference(20, 17));
	WriteLn(output, 'D_MAX_MIN ', Difference(32767, -32768));
	WriteLn(output, 'D_MIN_MAX ', Difference(-32768, 32767));
	WriteLn(output, 'D_WRAP_POS ', Difference(32767, -32767));
	WriteLn(output, 'D_WRAP_NEG ', Difference(-32768, 32766));
	WriteLn(output, 'D_ZERO ', Difference(-1234, -1234));
	Close(output);
end.
