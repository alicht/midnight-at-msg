class_name Cuts extends RefCounted
## The film camera: what each show looks like when the visitor just watches. One list of shots per stop.
## [seconds into the stop, frame, camera from, camera to, look from, look to, lens]   lens = degrees up and down
## frame: "" = places in the room. "b0".."b3" = close on Page, Trey, Mike or Fishman, measured from where they stand. "dog" / "whale" = places measured from the hot dog / whale, so the camera flies along. ">dog" / ">whale" = camera in the room, looking at the thing.
const V := {
	"The Garden": [[0, "", Vector3(-11, 3, 24), Vector3(4, 12, 20), Vector3(4, 9, -20), Vector3(0, 10, -24), 60]],
	"2010": [
		[0, "", Vector3(-6.5, 3.4, -9.5), Vector3(5.5, 3.0, -11.0), Vector3(0, 3.0, -20), Vector3(0, 3.2, -20), 50],
		[8, "dog", Vector3(-6.5, .4, -7.5), Vector3(-5.0, -1.6, -6.5), Vector3(0, .9, 0), Vector3(0, .9, 0), 42],
		[17, "dog", Vector3(-3.2, 2.3, -4.6), Vector3(-4.6, 1.5, -1.6), Vector3(0, 1.1, 0), Vector3(0, 1.0, .3), 44],
		[26, ">dog", Vector3(3.0, 2.3, 6.0), Vector3(5.5, 2.3, 0.0), Vector3(0, .4, 0), Vector3(0, .4, 0), 46],
		[36, "dog", Vector3(1.4, 3.4, 6.2), Vector3(-1.6, 3.0, 5.4), Vector3(-2.0, .2, -10), Vector3(-3.5, -.8, -10), 58],
		[46, "dog", Vector3(-7.5, 3.2, -5.0), Vector3(-6.5, -2.0, -6.5), Vector3(0, .8, 0), Vector3(0, .8, 0), 44],
		[56, ">dog", Vector3(-5.0, 6.4, -15.0), Vector3(-1.0, 6.0, -13.5), Vector3(0, .6, 0), Vector3(0, .6, 0), 42],
		[68, "", Vector3(-3, 3.2, -6.5), Vector3(0, 5.5, -3.0), Vector3(3, 3.4, -20), Vector3(1.5, 4.2, -20), 54]],
	"April 2022": [
		[0, ">whale", Vector3(-3.0, 2.4, 4.0), Vector3(-1.0, 2.5, 1.0), Vector3.ZERO, Vector3.ZERO, 56],
		[9, "whale", Vector3(9.0, 1.0, 8.0), Vector3(-7.5, 2.5, 9.0), Vector3.ZERO, Vector3.ZERO, 52],
		[20, "", Vector3(-9, 9.0, 17), Vector3(7, 6.5, 15), Vector3(0, 8, -12), Vector3(0, 7.5, -14), 60],
		[31, ">whale", Vector3(2.0, 3.6, -3.0), Vector3(0, 2.6, 2.0), Vector3.ZERO, Vector3.ZERO, 58],
		[42, "whale", Vector3(-8.0, 3.5, 8.0), Vector3(-10.0, -1.0, 5.0), Vector3.ZERO, Vector3.ZERO, 50]],
	"2012": [
		[0, "", Vector3(-9.0, 3.2, -10.0), Vector3(0, 3.6, -11.5), Vector3(0, 3.0, -20), Vector3(0, 3.4, -20), 50],
		[9, "", Vector3(11.5, 5.0, -12.5), Vector3(5.0, 7.5, -10.5), Vector3(2, 2.6, -20), Vector3(0, 2.6, -20), 48],
		[14.5, "b2", Vector3(.62, 1.74, 1.22), Vector3(.20, 1.70, 1.08), Vector3(.02, 1.56, 0), Vector3(.02, 1.57, 0), 36],
		[18, "", Vector3(-5.0, 2.9, -13.2), Vector3(4.5, 3.4, -13.6), Vector3(-2, 3.4, -20), Vector3(2, 3.4, -20), 46],
		[27, "", Vector3(0, 4.0, -4.0), Vector3(0, 9.5, 6.0), Vector3(0, 6, -18), Vector3(0, 6.5, -18), 56]],
	"2015": [
		[0, "", Vector3(-7.5, 3.0, 11.0), Vector3(-5.0, 3.2, 13.0), Vector3(0, 9, 25.6), Vector3(0, 7, 25.6), 58],
		[11, "", Vector3(-9.0, 2.8, 17.0), Vector3(-7.0, 5.0, 14.5), Vector3(0, 5.5, 25.6), Vector3(0, 6, 25.6), 58],
		[22, "", Vector3(9.5, 7.5, 13.0), Vector3(2.0, 9.0, 9.0), Vector3(0, 6.2, 25.6), Vector3(0, 6.5, 25.6), 54],
		[33, "", Vector3(-6.0, 2.5, 20.5), Vector3(-7.0, 3.0, 22.5), Vector3(0, 3.6, 25.6), Vector3(0, 4.6, 25.6), 62],
		[41, "", Vector3(0, 6.0, 8.0), Vector3(0, 11.0, 0.0), Vector3(0, 7, 25.6), Vector3(0, 7, 25.6), 56]],
	"2016": [
		[0, "", Vector3(-4.5, 3.0, -11.5), Vector3(3.5, 3.0, -12.5), Vector3(0, 3.2, -19), Vector3(0, 3.4, -19), 46],
		[10, "", Vector3(6.5, 2.8, -10.5), Vector3(-3.0, 3.6, -9.5), Vector3(0, 4.0, -18.5), Vector3(0, 5.0, -18.5), 50],
		[19.5, "", Vector3(0, 3.0, -8.5), Vector3(0, 7.0, -7.0), Vector3(0, 5.5, -18.5), Vector3(0, 8.0, -18.5), 60],
		[25.8, "b1", Vector3(.62, 1.74, 1.22), Vector3(.20, 1.70, 1.08), Vector3(.02, 1.56, 0), Vector3(.02, 1.57, 0), 36],
		[30, "", Vector3(-10.5, 8.5, -10.0), Vector3(-3.0, 10.5, -4.5), Vector3(0, 7.0, -18), Vector3(0, 7.0, -18), 56]],
	"2023": [
		[0, "", Vector3(-3.5, 3.6, -12.5), Vector3(1.5, 4.0, -13.0), Vector3(0, 2.9, -19), Vector3(0, 2.9, -19), 44],
		[12, "", Vector3(-8.5, 3.0, -8.5), Vector3(-5.0, 5.0, -6.0), Vector3(0, 5, -20), Vector3(0, 6, -20), 58],
		[22, "", Vector3(-6.0, 3.6, -12.5), Vector3(5.0, 3.8, -12.5), Vector3(-1, 2.8, -19), Vector3(1, 3.0, -19), 44],
		[38, "", Vector3(6.5, 3.2, -10.0), Vector3(-1.0, 6.0, -8.5), Vector3(0, 4.4, -18), Vector3(0, 6.5, -18), 54],
		[58, "", Vector3(-3.5, 3.0, -12.8), Vector3(1.0, 3.2, -13.0), Vector3(0, 3.6, -18.5), Vector3(0, 3.8, -18.5), 44],
		[70, "", Vector3(4.0, 4.2, -11.5), Vector3(-3.0, 4.6, -11.0), Vector3(0, 3.6, -18.5), Vector3(0, 4.0, -18.5), 46],
		[82, "", Vector3(-9.0, 6.0, -7.0), Vector3(3.0, 10.0, -4.0), Vector3(0, 5, -19), Vector3(0, 6, -19), 56],
		[96, "", Vector3(0, 3.4, -9.0), Vector3(0, 8.0, 0), Vector3(0, 5, -19), Vector3(0, 6, -19), 56]],
	"2017": [
		[0, "", Vector3(-4.0, 2.5, 9.0), Vector3(2.0, 4.5, 2.0), Vector3(0, 5, -14), Vector3(0, 9, -16), 62],
		[3.5, "", Vector3(-7.0, 2.8, -7.0), Vector3(-1.0, 3.2, -8.5), Vector3(0, 9, -19), Vector3(0, 8.5, -19), 66],
		[13, "", Vector3(11.0, 6.0, -10.0), Vector3(6.0, 11.0, -3.0), Vector3(-1, 7, -19), Vector3(0, 9, -19), 56],
		[19.5, "b1", Vector3(-1.45, 1.75, 1.35), Vector3(-1.05, 1.62, 1.60), Vector3(.05, 1.34, 0), Vector3(.05, 1.36, 0), 42],
		[23.5, "", Vector3(0, 4.0, -7.0), Vector3(0, 11.0, 10.0), Vector3(0, 9, -19), Vector3(0, 8, -19), 58]],
	"2024": [
		[0, "", Vector3(-7.0, 3.2, -9.5), Vector3(-1.0, 3.6, -10.5), Vector3(0, 6, -18), Vector3(0, 7.5, -18), 60],
		[6, "b0", Vector3(1.05, 1.82, 1.45), Vector3(.60, 1.78, 1.60), Vector3(.10, 1.36, .1), Vector3(.05, 1.40, .1), 42],
		[10, "", Vector3(6.5, 4.0, -8.0), Vector3(2.5, 5.5, -7.0), Vector3(0, 8.6, -18), Vector3(0, 8.0, -18), 54],
		[21, "", Vector3(0, 3.0, -9.5), Vector3(0, 6.0, -8.0), Vector3(0, 7.8, -18), Vector3(0, 7.4, -18), 52],
		[29, "", Vector3(-9.0, 6.0, -9.0), Vector3(-3.0, 9.5, -2.0), Vector3(0, 6.4, -18), Vector3(0, 6.6, -18), 54]],
	"2025": [
		[0, "", Vector3(-7.0, 3.0, -11.5), Vector3(5.0, 3.6, -12.0), Vector3(-2, 3.2, -18), Vector3(2, 3.4, -18), 48],
		[4.5, "", Vector3(-1.5, 4.0, -9.0), Vector3(0, 4.6, -10.0), Vector3(0, 9.4, -21.4), Vector3(0, 7.8, -21.4), 50],
		[8.0, "", Vector3(-3.4, 7.6, -13.2), Vector3(-1.8, 7.9, -13.9), Vector3(0, 9.15, -21.4), Vector3(0, 9.1, -21.4), 44],
		[11.8, "", Vector3(4.5, 3.0, -9.5), Vector3(2.0, 5.5, -8.5), Vector3(0, 7.5, -21), Vector3(0, 6.0, -21), 62],
		[20, "", Vector3(-9.0, 5.0, -10.5), Vector3(-2.0, 6.5, -9.5), Vector3(0, 3.4, -18.5), Vector3(0, 3.4, -18.5), 50],
		[24.8, "b1", Vector3(-1.45, 1.75, 1.35), Vector3(-1.05, 1.62, 1.60), Vector3(.05, 1.34, 0), Vector3(.05, 1.36, 0), 42],
		[28.5, "", Vector3(0, 2.8, -9.8), Vector3(0, 7.5, -4.0), Vector3(0, 5.0, -19), Vector3(0, 9.0, -19), 60],
		[38.4, "", Vector3(1.8, 3.6, -10.0), Vector3(.6, 4.6, -11.5), Vector3(0, 7.4, -21.4), Vector3(0, 7.6, -21.4), 52]],
	"2019": [
		[0, "", Vector3(-8.0, 3.2, -11.0), Vector3(4.0, 3.2, -12.0), Vector3(-2, 3.2, -18.5), Vector3(1.5, 3.2, -18.5), 46],
		[9, "", Vector3(-7.0, 3.0, -8.0), Vector3(-2.0, 4.6, -7.0), Vector3(-1, 7.5, -20.6), Vector3(0, 9.4, -20.6), 50],
		[17, "", Vector3(-6.5, 6.5, -5.0), Vector3(6.5, 7.5, -5.0), Vector3(-1.5, 10.4, -20.6), Vector3(1.5, 10.0, -20.6), 42],
		[26, "", Vector3(0, 3.0, -9.0), Vector3(0, 8.5, -3.0), Vector3(0, 6.5, -19), Vector3(0, 7.0, -19), 60]],
	"2011": [
		[0, "", Vector3(-4.5, 3.2, -12.5), Vector3(-.5, 3.4, -13.2), Vector3(-.5, 3.4, -18.2), Vector3(-.5, 3.8, -18.2), 42],
		[9, "", Vector3(5.5, 4.0, -8.0), Vector3(-4.5, 5.0, -7.0), Vector3(0, 6.0, -17), Vector3(-1.5, 5.6, -15), 56],
		[13.6, "b1", Vector3(1.55, 1.70, .75), Vector3(1.30, 1.66, 1.15), Vector3(.05, 1.38, 0), Vector3(.05, 1.40, 0), 42],
		[17, "", Vector3(-1.0, 6.4, -1.5), Vector3(1.0, 6.8, -3.5), Vector3(8, 6.6, -6), Vector3(-2, 6.6, -15), 48],
		[26, "", Vector3(0, 3.0, -7.0), Vector3(0, 10.0, 2.0), Vector3(0, 6.0, -18), Vector3(0, 6.0, -18), 58]],
	"2018": [
		[0, "", Vector3(-7.5, 3.0, -8.5), Vector3(-1.5, 4.5, -8.0), Vector3(0, 4, -17.4), Vector3(0, 8, -17.4), 58],
		[6.5, "b3", Vector3(1.55, 1.80, 1.15), Vector3(1.15, 1.95, 1.60), Vector3(0, 1.22, .1), Vector3(0, 1.26, .1), 42],
		[10, "", Vector3(6.0, 6.0, -9.5), Vector3(-1.0, 9.5, -9.5), Vector3(0, 9, -17.4), Vector3(0, 8.6, -17.4), 50],
		[16, ">trey", Vector3(-1.0, 3.0, -10.5), Vector3(0, 3.0, -8.0), Vector3(0, 1.2, 0), Vector3(0, 1.2, 0), 46],
		[20, "trey", Vector3(-2.4, 2.4, 3.0), Vector3(1.4, 1.9, 3.2), Vector3(.2, 1.2, 0), Vector3(.2, 1.2, 0), 50],
		[25.5, "mike", Vector3(2.4, 2.0, 3.2), Vector3(-1.2, 1.4, 3.6), Vector3(0, 1.2, 0), Vector3(0, 1.2, 0), 50],
		[29.5, "", Vector3(-9.0, 9.0, 8.0), Vector3(-1.0, 6.5, 8.0), Vector3(0, 6, -8), Vector3(0, 6, -14), 56]],
	"2013": [
		[0, "", Vector3(-8.0, 3.4, 9.0), Vector3(-1.0, 3.6, 9.5), Vector3(-.6, 2.8, 1.5), Vector3(-.6, 3.0, 1.5), 48],
		[9, "", Vector3(4.6, 3.8, 5.0), Vector3(2.4, 3.8, 5.6), Vector3(.3, 3.1, 1.5), Vector3(-.8, 3.2, 1.5), 42],
		[17, "", Vector3(-6.5, 4.2, 6.0), Vector3(-3.0, 4.0, 6.8), Vector3(-1.5, 3.2, 1.5), Vector3(.5, 3.0, 1.5), 42],
		[24, "", Vector3(5.5, 4.2, 8.0), Vector3(2.0, 9.0, 13.0), Vector3(0, 2.8, 1.5), Vector3(0, 3.0, 0), 50]],
	"2022": [
		[0, "", Vector3(-5.0, 3.2, -7.0), Vector3(0, 5.0, -7.5), Vector3(0, 8, -17), Vector3(0, 9.5, -16.4), 56],
		[9, "", Vector3(-6.5, 3.2, -12.2), Vector3(-2.6, 3.3, -12.6), Vector3(-4.4, 3.2, -18), Vector3(-4.0, 3.2, -18), 40],
		[13, "b0", Vector3(1.05, 1.82, 1.45), Vector3(.60, 1.78, 1.60), Vector3(.10, 1.36, .1), Vector3(.05, 1.40, .1), 42],
		[16, "", Vector3(4.0, 3.6, -7.0), Vector3(-1.0, 6.0, -7.5), Vector3(0, 9.5, -16.4), Vector3(0, 8.5, -17), 56],
		[22, "", Vector3(8.0, 5.0, -10.5), Vector3(1.0, 5.5, -10.5), Vector3(0, 4.0, -18.5), Vector3(0, 4.0, -18.5), 48],
		[31, "", Vector3(0, 3.4, -9.0), Vector3(0, 10.0, 3.0), Vector3(0, 5.5, -18), Vector3(0, 6.0, -18), 58]],
	"2002": [
		[0, "", Vector3(-5.0, 2.6, 3.5), Vector3(-2.0, 2.8, 1.0), Vector3(0, 6, -9), Vector3(0, 4.5, -8), 58],
		[3, "b2", Vector3(-1.45, 1.75, 1.35), Vector3(-1.05, 1.62, 1.60), Vector3(.05, 1.34, 0), Vector3(.05, 1.36, 0), 42],
		[6, "", Vector3(6.8, 2.6, -1.0), Vector3(4.6, 3.6, 2.6), Vector3(0, 3.6, -6.0), Vector3(0, 4.0, -6.5), 54],
		[14, "", Vector3(0, 3.0, 5.0), Vector3(0, 9.0, 10.0), Vector3(0, 5.0, -8), Vector3(0, 6.0, -12), 60]],
	"1998": [
		[0, "", Vector3(-3.6, 2.5, 1.2), Vector3(1.6, 2.4, .2), Vector3(0, 2.0, -6), Vector3(0, 1.8, -5), 50],
		[8, "", Vector3(3.4, 3.7, 1.0), Vector3(-2.6, 3.7, .8), Vector3(0, 1.7, -5.5), Vector3(-.6, 1.8, -5), 48],
		[13.5, "", Vector3(0, 3.0, 4.0), Vector3(0, 9.0, 9.0), Vector3(0, 4.5, -12), Vector3(0, 5.0, -16), 58]],
	"1995": [
		[0, "", Vector3(-8.0, 3.2, -11.0), Vector3(-4.0, 3.4, -12.6), Vector3(-4.5, 3.6, -18.2), Vector3(-1.5, 3.4, -18.4), 46],
		[8, "", Vector3(4.5, 3.2, -10.0), Vector3(1.0, 6.5, -10.5), Vector3(0, 7.0, -21), Vector3(0, 8.0, -22.4), 54],
		[13.6, "b1", Vector3(.62, 1.74, 1.22), Vector3(.20, 1.70, 1.08), Vector3(.02, 1.56, 0), Vector3(.02, 1.57, 0), 36],
		[17, "", Vector3(-3.5, 8.6, -13.5), Vector3(1.5, 8.8, -13.8), Vector3(0, 8.0, -22.4), Vector3(0, 8.0, -22.4), 40],
		[25, "", Vector3(0, 4.0, -8.0), Vector3(0, 8.5, 1.0), Vector3(0, 6.0, -19), Vector3(0, 6.0, -19), 58]],
	"1997": [
		[0, "", Vector3(-3.0, 2.4, 11.0), Vector3(-1.0, 2.5, 6.0), Vector3(0, 13, -4), Vector3(0, 15.5, -1), 64],
		[9, "", Vector3(-12.0, 9.0, 10.0), Vector3(-13.0, 11.0, -3.0), Vector3(0, 16.5, 0), Vector3(0, 17, 0), 56],
		[19, "", Vector3(0, 3.0, 13.0), Vector3(0, 9.0, 23.0), Vector3(0, 13.5, 0), Vector3(0, 12.5, 0), 62]],
	"Midnight": [
		[0, "", Vector3(-8.0, 3.0, 14.0), Vector3(-2.0, 3.2, 9.0), Vector3(0, 9, -14), Vector3(0, 10, -14), 62],
		[9.6, "", Vector3(0, 4.0, 6.0), Vector3(0, 13.0, 21.0), Vector3(0, 9, -14), Vector3(0, 8, -14), 66],
		[16, "b1", Vector3(.62, 1.74, 1.22), Vector3(.20, 1.70, 1.08), Vector3(.02, 1.56, 0), Vector3(.02, 1.57, 0), 36],
		[19, "", Vector3(7.0, 2.7, 7.0), Vector3(-6.0, 3.6, 6.0), Vector3(-2, 6, -10), Vector3(2, 6.5, -10), 62],
		[29, "", Vector3(0, 2.6, 10.0), Vector3(0, 11.0, 22.0), Vector3(0, 8, -14), Vector3(0, 9, -14), 64]],
}
## The instant each show is built around: the room goes dark, then everything hits at once. Seconds into the stop.
const HIT := {"2010": 15.0, "2012": 21.2, "2015": 12.0, "2016": 19.0, "2023": 14.0, "2017": 17.0, "2024": 23.0, "2025": 31.0, "2019": 22.0, "2011": 25.0, "2018": 22.0, "2013": 24.0, "2022": 27.0, "2002": 15.0, "1998": 14.0, "1995": 22.0, "1997": 21.0, "Midnight": 10.0}
## The opening: [show, seconds in, camera from, to, look from, to, lens, words]. A stop's own shot is used where the camera is INF.
const OPEN := [
	["2010", 20.0, "dog", Vector3(-3.6, 2.2, -4.4), Vector3(-4.8, 1.2, -2.2), Vector3(0, 1.0, 0), Vector3(0, 1.0, .3), 44, "THEY FLEW A HOT DOG"],
	["April 2022", 12.0, "whale", Vector3(5.0, 1.0, 9.0), Vector3(-3.0, 2.0, 9.0), Vector3.ZERO, Vector3.ZERO, 54, "THEY FLOODED THE ROOM"],
	["2017", 23.0, "", Vector3(5.0, 5.0, -5.0), Vector3(1.0, 9.0, 1.0), Vector3(0, 8, -19), Vector3(0, 8.5, -19), 60, "THEY BUILT A PIRATE SHIP"],
	["2019", 5.0, "", Vector3(-6.5, 3.2, -11.5), Vector3(-1.0, 3.3, -12.0), Vector3(-1.5, 3.2, -18.5), Vector3(1.0, 3.2, -18.5), 44, "THEY CLONED THEMSELVES"],
	["2024", 30.0, "", Vector3(0, 4.0, -9.0), Vector3(0, 6.5, -6.0), Vector3(0, 7.4, -18), Vector3(0, 7.4, -18), 54, "ONE BAND. ONE ROOM."],
	["Midnight", 12.0, "", Vector3(0, 5.0, 8.0), Vector3(0, 13.0, 20.0), Vector3(0, 9, -14), Vector3(0, 8, -14), 66, "AND YOU'RE IN THE CROWD."]]
static func pose(q: Array, u: float, sh: Show, t: float) -> Array:      # [camera place, look place, lens] for a shot; q from the frame on
	var e := lerpf(u, smoothstep(0.0, 1.0, u), .45); var c := (q[1] as Vector3).lerp(q[2], e); var l := (q[3] as Vector3).lerp(q[4], e); var f: String = q[0]
	if f != "":
		var o: Vector3 = sh.band[f.right(1).to_int()].position if f.begins_with("b") else sh.dog.position if f.ends_with("dog") else sh.ocean.pos if f.ends_with("whale") else _flyer(sh, "spaceT" if f.ends_with("trey") else "spaceM"); l += o; if not f.begins_with(">"): c += o
	c += Vector3(sin(t * .61) * .05, sin(t * .83 + 1.0) * .04, sin(t * .47 + 2.0) * .05); return [c, l, q[5]]      # a hand on the camera, barely
static func _flyer(sh: Show, n: String) -> Vector3:
	for x in sh.extra: if x.year == "2018": return (x.cast[n] as MultiMesh).get_instance_transform(0).origin
	return Vector3.ZERO
static func shot(year: String, s: float, long: float, sh: Show) -> Array:
	var L: Array = V[year]; var i := 0
	while i < L.size() - 1 and s >= L[i + 1][0]: i += 1
	var a: float = L[i][0]; var b: float = L[i + 1][0] if i < L.size() - 1 else long
	return pose((L[i] as Array).slice(1), clampf((s - a) / maxf(b - a, .1), 0, 1), sh, s)
