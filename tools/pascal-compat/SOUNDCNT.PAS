program SoundCounterProbe;
uses Crt, Sounds;
var
	output: text;
	counter: integer;
	elapsed: boolean;

procedure RunCase(labelText: string; sec, hSec: word;
	initialTimerTicks: word; initialCheckCounter, initialCheckHsec: integer;
	initialSystemTime, runTimerInterrupt: boolean;
	initialElapsedCounter, duration: integer);
begin
	SoundProbeSetTime(0, 0, sec, hSec);
	TimerTicks := initialTimerTicks;
	SoundTimeCheckCounter := initialCheckCounter;
	SoundTimeCheckHsec := initialCheckHsec;
	UseSystemTimeForElapsed := initialSystemTime;
	if runTimerInterrupt then SoundProbeTick;
	counter := initialElapsedCounter;
	elapsed := SoundHasTimeElapsed(counter, duration);
	WriteLn(output, labelText, ' ', Ord(elapsed), ' ', counter, ' ',
		SoundTimeCheckCounter, ' ', Ord(UseSystemTimeForElapsed), ' ',
		SoundTimeCheckHsec, ' ', TimerTicks);
end;

begin
	Assign(output, 'SOUNDCNT.OUT');
	Rewrite(output);
	RunCase('first-sample-pit', 0, 30, 100, 3, 0, false, false, 594, 6);
	RunCase('same-hundredth-pit', 0, 30, 101, 3, 30, false, false, 600, 6);
	RunCase('seconds-change-same-hundredth-pit', 15, 30, 300, 3, 30,
		false, false, 1794, 6);
	RunCase('even-tick-odd-handoff-system', 12, 60, 207, 2, 59,
		false, true, 1253, 7);
	RunCase('changed-hundredth-below-threshold', 12, 60, 208, 3, 59,
		false, false, 1259, 2);
	RunCase('hundredth-wrap-handoff-system', 20, 0, 333, 3, 99,
		false, false, 1995, 5);
	Close(output);
	SoundUninstall;
end.
