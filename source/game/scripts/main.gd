extends Node3D
const SHOTS := {
	hendge_bed = [Vector3(0.6, 3.4, -14.3), Vector3(1.2, 2.55, -17.8), 50.0, 271.5], hendge_flat = [Vector3(-3.0, 6.4, -9.5), Vector3(-0.6, 2.0, -20.5), 70.0, 277.8], hendge_fold = [Vector3(1.6, 3.0, -4), Vector3(-1.5, 5.2, -19), 74.0, 281.6], hendge_jets = [Vector3(0.4, 2.4, -9.0), Vector3(-0.6, 4.2, -18.4), 74.0, 325.4], hendge_pile = [Vector3(-1.6, 3.2, -12.0), Vector3(-2.6, 3.4, -18.4), 62.0, 296.9],
	hendge_enter = [Vector3(-7.0, 5.4, -10.5), Vector3(-10.5, 2.2, -19), 66.0, 288.6], hendge_ride = [Vector3(1.0, 3.6, -11.6), Vector3(2.6, 3.4, -17.8), 66.0, 307.0], hendge_tela = [Vector3(2.5, 2.6, -8.0), Vector3(3.0, 5.4, -19), 74.0, 315.5], hendge_wolfe = [Vector3(-0.6, 3.2, -11.6), Vector3(-1.4, 3.6, -18.4), 72.0, 330.6],
	hendge_sloth = [Vector3(-2.2, 2.9, -13.0), Vector3(-1.9, 2.75, -17.8), 58.0, 340.0], hendge_wilson = [Vector3(-4.2, 3.1, -14.6), Vector3(-5.3, 2.75, -18.0), 44.0, 334.4], hendge_beast = [Vector3(2.2, 3.3, -5.0), Vector3(4.5, 2.2, -1.2), 66.0, 313.6], hendge_floor = [Vector3(1.0, 1.75, 0.2), Vector3(0.1, 1.05, 3.6), 70.0, 344.0],
	hendge_key7 = [Vector3(0.6, 1.68, -13.2), Vector3(-0.4, 4.0, -20), 80.0, 298.0], hendge_key7b = [Vector3(0.6, 1.68, -13.2), Vector3(-0.4, 4.0, -20), 80.0, 308.0], hendge_liz = [Vector3(-1.6, 3.4, -15.0), Vector3(-2.6, 2.9, -18), 46.0, 292.7], hendge_puppet = [Vector3(4.2, 4.9, -5.6), Vector3(-0.4, 6.4, -4.2), 66.0, 359.1], hendge_forbin = [Vector3(1.6, 3.6, -14.0), Vector3(5.3, 3.0, -17.8), 46.0, 293.0],
	hendge_top = [Vector3(-2.0, 7.5, -10.0), Vector3(-1.6, 8.6, -18.7), 66.0, 359.0], hendge_bird = [Vector3(1.6, 1.68, -1.0), Vector3(-0.5, 6.0, -11), 80.0, 364.2], hendge_side = [Vector3(13.5, 8.5, -9.5), Vector3(-1, 4.2, -18.5), 72.0, 346.0], hendge_wide = [Vector3(-6, 8.0, 14), Vector3(0, 5.6, -16), 66.0, 369.2],
	rain_key6 = [Vector3(0.6, 1.66, -11.8), Vector3(0.6, 3.2, -20.0), 74.0, 240.4], rain_gold = [Vector3(5.5, 4.6, -11.5), Vector3(-1.0, 4.6, -18.5), 66.0, 234.4], cats_stage = [Vector3(-3.5, 4.6, -12.5), Vector3(0.5, 4.4, -26), 66.0, 434.2], rain_huddle = [Vector3(0.5, 3.0, -13.2), Vector3(0.2, 3.0, -18.5), 56.0, 227.5], rain_row = [Vector3(-1.5, 2.4, -10.5), Vector3(0, 4.0, -18), 76.0, 239.5], rain_wave = [Vector3(0, 4.2, 2.5), Vector3(0, 6.6, -18), 62.0, 246.8], rain_amber = [Vector3(-9.5, 7.5, -27), Vector3(1.5, 6.0, -12), 78.0, 253.6],
	rain_side = [Vector3(-15.5, 6.0, -9), Vector3(1, 5.6, -18.5), 66.0, 244.6], rain_close = [Vector3(-3.4, 4.3, -14.4), Vector3(-1.2, 4.6, -18.2), 60.0, 238.4], cats_dogs = [Vector3(-4, 3.4, 6), Vector3(0, 7.5, -14), 74.0, 432.5], cats_near = [Vector3(5, 2.4, -6), Vector3(0, 5.5, -20), 72.0, 435.5],
	glass_floor = [Vector3(-5.5, 1.75, 13.2), Vector3(0, 7.6, 25.6), 72.0, 189.8], glass_side = [Vector3(21.5, 9.5, 11), Vector3(0, 6.8, 25.6), 50.0, 194.6], glass_wide = [Vector3(-26, 15, -8), Vector3(0, 6, 22), 58.0, 199.0], glass_close = [Vector3(5.2, 2.6, 18.8), Vector3(0, 8.4, 25.6), 76.0, 204.6],
	glass_band = [Vector3(-4.6, 3.5, 21.6), Vector3(0, 1.9, 25.6), 62.0, 181.5], glass_drop = [Vector3(9.5, 4.5, 14.5), Vector3(0, 6.6, 25.6), 66.0, 185.6], glass_amber = [Vector3(-14, 7.5, 9), Vector3(0, 6.6, 25.6), 54.0, 210.5], glass_smoke = [Vector3(4, 13, -12), Vector3(0, 6.5, 25.6), 46.0, 216.0],
	cart_front = [Vector3(1.0, 2.6, -11.2), Vector3(0.4, 3.0, -20), 74.0, 150.0], cart_wide = [Vector3(-3, 5.5, 2), Vector3(0, 4.6, -20), 60.0, 157.5], cart_fish = [Vector3(5.2, 3.1, -14.6), Vector3.ONE, 50.0, 0.0], cart_ride = [Vector3(-8.0, 4.4, -14.0), Vector3(-1, 3.0, -21), 66.0, 163.0],
	cart_back = [Vector3(1.5, 5.6, -13.5), Vector3(-2.5, 4.6, -28.5), 60.0, 154.2], cart_floor = [Vector3(17.5, 6.2, -9.5), Vector3(8.5, 2.4, -20.5), 62.0, 159.0], cart_people = [Vector3(-3.4, 4.2, -23.6), Vector3(-1.2, 4.1, -29), 62.0, 160.0],
	ship_front = [Vector3(1.5, 1.68, -1), Vector3(0, 8.0, -17), 74.0, 397.0], ship_side = [Vector3(-13, 4.5, -6), Vector3(0.5, 8.2, -17), 70.0, 398.5], ship_fire = [Vector3(-2, 5, 5), Vector3(0, 7.6, -17), 58.0, 402.0], ship_sea = [Vector3(33, 19, 26), Vector3(-2, 6, -8), 68.0, 396.0],
	ship_gun = [Vector3(-6.0, 3.6, -14.2), Vector3(-9.6, 3.2, -18), 58.0, 413.35], ship_flag = [Vector3(3.5, 9.5, -8.5), Vector3(1.6, 11.4, -16), 52.0, 396.5],
	whale_close = [Vector3(1.5, 6.2, 11.5), Vector3.ZERO, 66.0, 85.0], whale_eye = [Vector3(-13.5, 8.2, 3.0), Vector3.ZERO, 58.0, 116.0],
	whale_under = [Vector3(3, 1.68, 2), Vector3.ZERO, 74.0, 82.0], whale_side = [Vector3(3, 1.68, 7), Vector3.ZERO, 62.0, 115.0], whale_wide = [Vector3(27, 12, 16), Vector3(0, 7, -5), 62.0, 118.0], whale_stage = [Vector3(9, 5.5, -2), Vector3(-1, 4.5, -20), 74.0, 120.0], dolphins = [Vector3(0, 1.68, 6), Vector3.ZERO, 44.0, 92.0], whale_enter = [Vector3(4, 1.68, 4), Vector3.ZERO, 60.0, 53.0],
	fly_trey = [Vector3(-6.8, 8.6, -.3), Vector3(-5.6, 8.35, -2.1), 42.0, 5, 23.0], fly_mike = [Vector3(1.7, 9.1, -5.1), Vector3(3.2, 8.9, -6.8), 42.0, 5, 23.0], truck_side = [Vector3(-3.5, 4.2, 9.0), Vector3(-.6, 3.0, 1.5), 50.0, 6, 15.0], faces = [Vector3(2.2, 1.66, 3.0), Vector3(2.6, 1.55, 8), 50.0, 40.0], faces2 = [Vector3(-3.0, 1.62, 5.0), Vector3(-3.4, 1.52, 9), 34.0, 40.0], backs = [Vector3(-4, 1.68, 4), Vector3(-4.5, 1.2, -1), 60.0, 24.0], meet = [Vector3(-1.2, 1.62, -8.0), Vector3(-1.6, 1.25, -3), 62.0, 24.0], play_fill0 = [Vector3(7.3, 4.2, -22.9), Vector3(6.05, 2.75, -22.6), 58.0, 101.35], play_fill1 = [Vector3(7.3, 4.2, -22.9), Vector3(6.05, 2.75, -22.6), 58.0, 101.62], play_fill2 = [Vector3(7.3, 4.2, -22.9), Vector3(6.05, 2.75, -22.6), 58.0, 101.92], play_fill3 = [Vector3(7.3, 4.2, -22.9), Vector3(6.05, 2.75, -22.6), 58.0, 102.2], port_trey = [Vector3(-2.05, 3.62, -19.45), Vector3(-2.38, 3.50, -20.5), 34.0, 100.0], port_trey2 = [Vector3(-3.4, 3.6, -19.7), Vector3(-2.38, 3.3, -20.5), 40.0, 101.0], port_mike = [Vector3(1.95, 3.62, -19.45), Vector3(1.62, 3.50, -20.5), 34.0, 100.0], port_mike2 = [Vector3(0.6, 3.6, -19.7), Vector3(1.62, 3.3, -20.5), 40.0, 101.0], port_page = [Vector3(-6.75, 3.62, -20.4), Vector3(-6.98, 3.50, -21.6), 34.0, 100.0], port_page2 = [Vector3(-6.0, 3.7, -20.3), Vector3(-7.0, 3.3, -21.6), 40.0, 101.0], port_fish = [Vector3(5.75, 3.35, -21.95), Vector3(6.1, 3.02, -23.0), 34.0, 100.0], port_fish2 = [Vector3(7.2, 3.5, -22.5), Vector3(6.1, 3.2, -23.0), 40.0, 101.0], play_keys0 = [Vector3(-6.75, 3.55, -20.75), Vector3(-7.35, 2.92, -21.32), 55.0, 100], play_keys1 = [Vector3(-6.75, 3.55, -20.75), Vector3(-7.35, 2.92, -21.32), 55.0, 100.4], film_front = [Vector3(-.4, 3.25, -17.0), Vector3(-.4, 2.85, -20.5), 58.0, 100.0], film_drums = [Vector3(4.6, 3.7, -21.0), Vector3(6.2, 2.75, -22.7), 56.0, 100.0], film_keys = [Vector3(-6.55, 3.75, -20.55), Vector3(-7.3, 2.85, -21.4), 60.0, 100.0], play_trey0 = [Vector3(-2.3, 3.1, -18.9), Vector3(-2.4, 2.95, -20.5), 42.0, 100], play_trey1 = [Vector3(-2.3, 3.1, -18.9), Vector3(-2.4, 2.95, -20.5), 42.0, 100.15], play_trey2 = [Vector3(-2.3, 3.1, -18.9), Vector3(-2.4, 2.95, -20.5), 42.0, 100.3], play_trey3 = [Vector3(-2.3, 3.1, -18.9), Vector3(-2.4, 2.95, -20.5), 42.0, 100.45], play_mike0 = [Vector3(1.5, 3.1, -18.9), Vector3(1.6, 2.95, -20.5), 42.0, 100], play_mike1 = [Vector3(1.5, 3.1, -18.9), Vector3(1.6, 2.95, -20.5), 42.0, 100.15], play_mike2 = [Vector3(1.5, 3.1, -18.9), Vector3(1.6, 2.95, -20.5), 42.0, 100.3], play_mike3 = [Vector3(1.5, 3.1, -18.9), Vector3(1.6, 2.95, -20.5), 42.0, 100.45], play_fish0 = [Vector3(7.3, 4.2, -22.9), Vector3(6.05, 2.75, -22.6), 58.0, 100], play_fish1 = [Vector3(7.3, 4.2, -22.9), Vector3(6.05, 2.75, -22.6), 58.0, 100.15], play_fish2 = [Vector3(7.3, 4.2, -22.9), Vector3(6.05, 2.75, -22.6), 58.0, 100.3], play_fish3 = [Vector3(7.3, 4.2, -22.9), Vector3(6.05, 2.75, -22.6), 58.0, 100.45], play_page0 = [Vector3(-6.2, 4.2, -22.6), Vector3(-6.95, 2.9, -21.3), 60.0, 100], play_page1 = [Vector3(-6.2, 4.2, -22.6), Vector3(-6.95, 2.9, -21.3), 60.0, 100.15], play_page2 = [Vector3(-6.2, 4.2, -22.6), Vector3(-6.95, 2.9, -21.3), 60.0, 100.3], play_page3 = [Vector3(-6.2, 4.2, -22.6), Vector3(-6.95, 2.9, -21.3), 60.0, 100.45], gear_trey = [Vector3(-2.3, 3.0, -18.6), Vector3(-2.4, 2.75, -20.5), 50.0, 100.0], gear_mike = [Vector3(1.5, 3.0, -18.6), Vector3(1.6, 2.75, -20.5), 50.0, 100.0], gear_page = [Vector3(-3.9, 4.3, -20.0), Vector3(-6.6, 2.4, -21.3), 62.0, 100.0], gear_fish = [Vector3(5.0, 3.6, -20.2), Vector3(6.1, 2.3, -22.8), 58.0, 100.0], snow_ring = [Vector3(-3, 7.5, -8.0), Vector3(0, 2.0, -21.5), 74.0, 8, 9.0], riders4 = [Vector3(13.75, 7.75, 20.15), Vector3(13, 7.15, 21.25), 48.0, 24.0], riders1 = [Vector3(14.30, 8.3, 18.4), Vector3(13.00, 7.1, 21.4), 50.0, 24.0], riders2 = [Vector3(10.40, 7.8, 21.7), Vector3(13.00, 7.0, 21.75), 66.0, 24.0], riders3 = [Vector3(11.70, 7.75, 19.3), Vector3(13.00, 7.3, 20.75), 50.0, 24.0], gear_fish2 = [Vector3(6.9, 3.35, -20.9), Vector3(6.05, 2.5, -23.0), 48.0, 100.0], stagefront = [Vector3(-2.0, 2.9, -15.3), Vector3(.2, 3.0, -19.5), 62.0, 5.0], stagefront2 = [Vector3(-2.0, 2.9, -15.3), Vector3(.2, 3.0, -19.5), 62.0, 6.8], tour_floor = [Vector3(5, 1.68, 9), Vector3(9, 5, -4), 74.0, 24.0], tour_stage = [Vector3(.6, 3.5, -18.2), Vector3(0, 7, 8), 80.0, 24.0], tour_low = [Vector3(-22.5, 7.1, 3), Vector3(1, 4, -15), 72.0, 330.0], tour_up = [Vector3(-34, 19.3, 20), Vector3(2, 5, -10), 72.0, 30.0], tour_cat = [Vector3(9.5, 20.6, 12.9), Vector3(-1, 3, -13), 76.0, 330.0], rafters = [Vector3(-3, 1.68, 10), Vector3(-26, 16.5, -12), 74.0, 4.0], rafters2 = [Vector3(3, 1.68, 10), Vector3(26, 16.5, -12), 74.0, 4.0], ceiling = [Vector3(-2, 1.68, 12), Vector3(1, 14, -2), 80.0, 4.0],                                                    # camera, target, fov, show time
	dance = [Vector3(-3, 2.7, -12.5), Vector3(.5, 3.6, -24), 72.0, 6.5], reveal = [Vector3(6.5, 1.68, 15), Vector3(13, 5.6, 27), 62.0, 17.0],
	under = [Vector3(11.7, 1.68, 1.0), Vector3(13.2, 7.0, 6.2), 80.0, 39.0], drop = [Vector3(-6, 1.68, 15), Vector3(10, 7.5, 2), 74.0, 37.0],
	ride = [Vector3(19.5, 7.6, 6.5), Vector3(13, 6.9, 7.2), 58.0, 37.5], seats = [Vector3(-31, 19.5, 27), Vector3(4, 7, -6), 64.0, 41.0], landing = [Vector3(5, 1.9, -11.5), Vector3(11.5, 4.2, -21), 74.0, 68.5],
	countdown = [Vector3(-3, 1.68, 13), Vector3(1.5, 13.5, -10), 82.0, 423.6], midnight = [Vector3(-5, 1.68, 24), Vector3(1, 9.5, -8), 74.0, 436.0]}
const SHOTS2 := {
	roof_back = [Vector3(.6, 4.2, -28.5), Vector3(0, 11.5, 0), 100.0, 40.0], roof_floor = [Vector3(-2.5, 1.68, 12.6), Vector3(0, 9, -14), 56.0, 34.0], roof_seat = [Vector3(21.8, 5.7, 5.9), Vector3(0, 10, -18), 56.0, 34.0], roof_top = [Vector3(-34.0, 19.2, 20.0), Vector3(2, 14, -10), 72.0, 34.0],
	ice_dance = [Vector3(.6, 1.9, -8.5), Vector3(0, 4.6, -19), 72.0, 2, 10.0], ice_near = [Vector3(-4.5, 3.0, -14.4), Vector3(-1.0, 3.0, -18.2), 66.0, 2, 8.6], ice_pour = [Vector3(1.0, 2.2, -8.5), Vector3(0, 6.0, -19), 74.0, 2, 17.0], ice_flood = [Vector3(3.5, 3.0, -13.6), Vector3(-1.5, 3.4, -18.6), 72.0, 2, 21.5], ice_freeze = [Vector3(1.0, 3.4, -13.2), Vector3(0, 2.6, -18.3), 60.0, 2, 29.4], ice_treat = [Vector3(1.0, 3.0, -12.0), Vector3(0, 3.0, -18.3), 72.0, 2, 26.3], ice_fish = [Vector3(.2, 3.6, -15.2), Vector3(-.4, 3.0, -18.3), 40.0, 2, 28.9], ice_boom = [Vector3(.6, 1.9, -9.5), Vector3(0, 5.0, -18.3), 74.0, 2, 32.3], ice_rocket = [Vector3(3, 2.0, -7), Vector3(.6, 6.2, -15), 74.0, 2, 35.0],
	clone_wide = [Vector3(.6, 1.9, -6.5), Vector3(0, 6.4, -20), 74.0, 3, 13.0], clone_near = [Vector3(-3.0, 3.0, -13.6), Vector3(-3.4, 3.2, -18), 66.0, 3, 9.6], clone_trey = [Vector3(-1.4, 11.6, -15.6), Vector3(-2.2, 11.6, -20.6), 66.0, 3, 16.0], clone_stuck = [Vector3(1.5, 1.9, -9), Vector3(-1.5, 7.2, -20), 72.0, 3, 35.0],
	steam_kettle = [Vector3(.8, 2.8, -13.8), Vector3(-.6, 3.0, -18.1), 60.0, 4, 7.5], steam_wide = [Vector3(-1, 1.9, -5), Vector3(0, 7.5, -18), 78.0, 4, 19.0], steam_fan = [Vector3(-2.0, 5.2, -9.8), Vector3(-3.4, 5.8, -14), 60.0, 4, 15.5], steam_lift = [Vector3(1, 4.2, -13.2), Vector3(-.4, 5.6, -20.5), 66.0, 4, 28.0],
	merc_nets = [Vector3(.6, 1.9, -7.5), Vector3(0, 6.2, -17.5), 76.0, 5, 13.0], merc_near = [Vector3(1.4, 6.4, -12.4), Vector3(0.6, 6.6, -17.4), 60.0, 5, 13.0], merc_fly = [Vector3(-.5, 4.0, 1.5), Vector3(-3.0, 7.2, -5), 70.0, 5, 21.0], merc_mid = [Vector3(1.0, 1.9, 5), Vector3(0, 6.5, -12), 80.0, 5, 27.0],
	truck_side = [Vector3(1.6, 1.85, 6.0), Vector3(-.5, 2.75, 1.2), 72.0, 6, 10.0], truck_cab = [Vector3(8.6, 2.0, 6.0), Vector3(3.4, 1.9, 1.4), 62.0, 6, 16.0], truck_top = [Vector3(-2.4, 4.2, 5.6), Vector3(-.4, 3.0, 1.3), 66.0, 6, 26.0], truck_wide = [Vector3(-15, 11, 16), Vector3(0, 2, 0), 56.0, 6, 12.0],
	yr_quart = [Vector3(-1.5, 2.6, -13.8), Vector3(-3.6, 3.0, -18.2), 66.0, 7, 9.0], yr_wide = [Vector3(.6, 1.9, -7.6), Vector3(0, 6.4, -16), 78.0, 7, 11.5], yr_mid = [Vector3(.6, 2.2, -8.0), Vector3(0, 4.6, -18), 80.0, 7, 29.0], yr_choir = [Vector3(4.0, 3.2, -14.2), Vector3(5.5, 3.0, -18.4), 70.0, 7, 27.8], yr_kick = [Vector3(1.0, 2.3, -11.6), Vector3(0, 3.0, -18), 76.0, 7, 35.15], yr_fly = [Vector3(0, 3.5, -6.0), Vector3(1.0, 8.0, -13), 78.0, 7, 21.0],
	sn_wide = [Vector3(.8, 1.9, 0.5), Vector3(0, 5.0, -14), 78.0, 8, 14.0], sn_near = [Vector3(.2, 2.2, 4.0), Vector3(-1.0, 3.0, -1.0), 62.0, 8, 15.0], sn_disco = [Vector3(0, 2.0, 15.0), Vector3(0, 8.5, -4), 74.0, 8, 13.5], sn_ring = [Vector3(1.5, 3.2, -11.5), Vector3(0, 2.4, -19), 80.0, 8, 9.0], sn_pop = [Vector3(-6.5, 2.6, -13.6), Vector3(-8.9, 2.4, -17.6), 50.0, 8, 19.2], sn_mid = [Vector3(0, 1.9, 5.6), Vector3(0, 4.6, -16), 80.0, 8, 23.5], sn_ball = [Vector3(1.0, 2.0, 14.0), Vector3(0, 18.0, 0), 40.0, 8, 4.0],
	cr_stage = [Vector3(.4, 2.4, -12.6), Vector3(0, 3.0, -18), 80.0, 9, 9.0], cr_near = [Vector3(-3.6, 3.0, -14.2), Vector3(-5.6, 2.9, -18), 60.0, 9, 8.0], cr_lane = [Vector3(.0, 1.9, 6.0), Vector3(0, 1.4, -6), 66.0, 9, 12.5], cr_mid = [Vector3(0, 1.9, 5.4), Vector3(0, 4.4, -18), 80.0, 9, 17.0], cr_right = [Vector3(4.6, 3.0, -14.2), Vector3(5.6, 2.9, -18), 66.0, 9, 11.0],
	fa_wide = [Vector3(.8, 1.9, -8.8), Vector3(0, 4.6, -20), 78.0, 10, 12.0], fa_near = [Vector3(1.6, 3.2, -14.6), Vector3(-.2, 3.2, -18.6), 64.0, 10, 11.0], fa_vdg = [Vector3(-3.0, 3.0, -14.2), Vector3(-5.2, 3.5, -18.2), 60.0, 10, 9.3], fa_mid = [Vector3(.8, 1.9, -7.0), Vector3(0, 6.6, -20), 78.0, 10, 24.5], fa_baby = [Vector3(1.4, 6.4, -15.4), Vector3(0, 7.9, -22.4), 44.0, 10, 24.4], fa_bed = [Vector3(1.8, 8.6, -16.4), Vector3(0, 7.9, -22.4), 44.0, 10, 17.0], fa_flash = [Vector3(.8, 1.9, -8.8), Vector3(0, 5.4, -20), 70.0, 10, 20.0],
	ud_up = [Vector3(-1.0, 1.9, 9.6), Vector3(0, 13.0, -1.0), 82.0, 11, 9.0], ud_udder = [Vector3(2.0, 1.9, 13.0), Vector3(0, 13.6, 0), 66.0, 11, 14.0], ud_wide = [Vector3(-30, 14, 16), Vector3(0, 12, -3), 56.0, 11, 18.5], ud_mid = [Vector3(-1.0, 1.9, 10.0), Vector3(0, 11.0, -3), 84.0, 11, 25.0],
	roof_photo = [Vector3(27.91, 5.96, 25.07), Vector3(13.25, 7.43, 11.55), 39.6, 1, 10.0],
	quiet_knicks = [Vector3(0, 9.0, 24.0), Vector3(0, 23.5, -50), 74.0, 1, 10.0], quiet_rangers = [Vector3(0, 9.0, -14.0), Vector3(0, 23.5, 50), 74.0, 1, 10.0], quiet_near = [Vector3(10, 17, 26), Vector3(26, 23.5, 44), 50.0, 1, 10.0], quiet_cups = [Vector3(-10, 17, 26), Vector3(-26, 23.5, 44), 50.0, 1, 10.0], quiet_stage = [Vector3(1.5, 5.0, -28.0), Vector3(0, 14, 20), 100.0, 1, 10.0], quiet_ktail = [Vector3(6, 17, -26), Vector3(16, 23.5, -48), 50.0, 1, 10.0], quiet_khead = [Vector3(-6, 17, -26), Vector3(-16, 23.5, -48), 50.0, 1, 10.0],                                                          # later productions: camera, target, fov, slot, seconds into it
	face_drift = [Vector3(1.5, 1.68, -4), Vector3(0, 8.0, -18), 76.0, 0, 16.0], face_join = [Vector3(0.6, 1.68, -6.5), Vector3(0, 7.0, -18), 74.0, 0, 23.4], face_front = [Vector3(0, 5.0, 3), Vector3(0, 7.6, -18), 52.0, 0, 25.5], face_near = [Vector3(1.2, 6.6, -11.0), Vector3(0, 7.2, -17.5), 62.0, 0, 25.0],
	face_side = [Vector3(-11.5, 6.5, -9.5), Vector3(0, 6.4, -19), 66.0, 0, 30.5], face_robe = [Vector3(2.2, 2.9, -14.2), Vector3(3.4, 3.0, -18), 56.0, 0, 11.0], face_wide = [Vector3(-20, 14, 14), Vector3(0, 7, -15), 58.0, 0, 33.5], face_coils = [Vector3(0.6, 1.68, 1), Vector3(0, 8.5, -16), 82.0, 0, 8.5]}
var crowd: Crowd; var hud := Hud.new(); var tour := Tour.new(); var player := Player.new(); var show_ := Show.new(); var env: Environment; var look := Look.new(); var check := Check.new()
func plain(n: Node) -> void:                                           # the one shadow light only reaches the stage: the building, beams and falling things need not be drawn twice
	for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
		var f: String = g.material_override.shader.resource_path.get_file().get_basename() if g.material_override is ShaderMaterial else ""
		if f in ["surface", "beam", "flare", "falling", "puff", "fountain", "rain", "banner", "mist", "snow", "burst", "wrist", "bubble"]: g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
var web: JavaScriptObject; var packs := {}
func ask(year: String) -> void:                                        # start (or move up) the download of a show, without waiting
	if web: for y: String in Show.wants(year): for n: String in Show.PARTS[y]: if not packs.has(n): web.gardenPack(n)
func bring(year: String) -> void:                                      # download a show's models if need be, then build it
	ask(year)
	for y: String in Show.wants(year):
		if show_.built.has(y): continue
		if web:
			for n: String in Show.PARTS[y]:
				while not packs.has(n) and not web.gardenGot(n): await get_tree().process_frame
				if packs.has(n): continue
				packs[n] = true; var f := FileAccess.open("/tmp/%s.pck" % n, FileAccess.WRITE); f.store_buffer(JavaScriptBridge.js_buffer_to_packed_byte_array(web.gardenTake(n))); f.close(); if not ProjectSettings.load_resource_pack("/tmp/%s.pck" % n): push_error("could not open the pack " + n)
		if not show_.built.has(y): show_.raise_(y); plain(show_)
		await get_tree().process_frame
func _ready() -> void:
	web = JavaScriptBridge.get_interface("window") if OS.has_feature("web") else null
	var t := Time.get_ticks_msec(); _env()
	var a := Arena.new(); add_child(a); a.build(); crowd = Crowd.new(); add_child(crowd); crowd.build(); var c := crowd
	add_child(show_); show_.crowd = crowd; show_.build(a); add_child(player); player.position = Vector3(5, 0, 9); player.face(-.12); add_child(look); look.setup(player.cam); look.level(12, true)
	print("people ", c.count, "  build ms ", Time.get_ticks_msec() - t)
	add_child(tour); tour.setup(self); if not OS.get_cmdline_user_args().is_empty(): crowd.floor_(1.0)
	plain(a); plain(show_)
	add_child(hud); hud.setup(self, OS.get_cmdline_user_args().is_empty()); add_child(check); check.setup(self)
	if OS.get_environment("TEASER"): _teaser(OS.get_environment("TEASER"))
	if OS.get_environment("FILM"): _film(OS.get_environment("FILM").split(":"))
	if OS.get_environment("CHECK"): _check_test(OS.get_environment("CHECK"))
	if OS.get_environment("NEWCOMER"): _newcomer(OS.get_environment("NEWCOMER"))
	for s in OS.get_cmdline_user_args():
		if s.begins_with("--shots="): _shots(s.trim_prefix("--shots="))
		elif s == "--walktest": _walktest()
		elif s == "--tourtest": _tourtest()
		elif s.begins_with("--stops="): _stops(s.trim_prefix("--stops="))
		elif s == "--perf": _perf()
		elif s == "--ablate": _ablate()
func _env() -> void:
	var e := Environment.new(); env = e; e.background_mode = Environment.BG_COLOR; e.background_color = Color(.004, .006, .008); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.35, .45, .6); e.ambient_light_energy = .12
	e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.tonemap_exposure = 1.15; e.glow_enabled = true; e.glow_intensity = .62; e.glow_bloom = .05; e.glow_hdr_threshold = .92
	e.fog_enabled = true; e.fog_light_color = Color(.02, .03, .04); e.fog_density = .006; var w := WorldEnvironment.new(); w.environment = e; add_child(w)
func _press(k: Key, on: bool) -> void: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = on; Input.parse_input_event(e)
func _walktest() -> void:
	for c: Array in [["forward from start", KEY_W, Vector3(-1.5, 0, 9), 0.0], ["back into mix position", KEY_S, Vector3(0, 0, 13.5), 0.0], ["stage barrier", KEY_W, Vector3(0, 0, -13.5), 0.0], ["side wall", KEY_D, Vector3(13.5, 0, 0), 0.0], ["round stage (stops 4.2 m from z 25.6)", KEY_A, Vector3(5.5, 0, 25.6), 0.0]]:
		player.position = c[2]; player.vel = Vector3.ZERO; _press(c[1], true); var t := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t < 2500: await get_tree().process_frame
		_press(c[1], false); print("WALK ", c[0], ": ", c[2], " -> ", player.position.snapped(Vector3.ONE * .01)); await get_tree().process_frame
	player.face(0.0); var y := 0.0; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; var m := InputEventMouseMotion.new(); m.relative = Vector2(200, -80); m.screen_relative = m.relative; Input.parse_input_event(m); await get_tree().create_timer(1.5).timeout
	print("LOOK yaw ", y, " -> ", snappedf(player.yaw, .01), " (expected -0.38)"); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; player.face(0.0)
	for i in 4: var q := InputEventMouseButton.new(); q.button_index = MOUSE_BUTTON_WHEEL_UP; q.pressed = true; q.factor = 1.0; Input.parse_input_event(q)
	await get_tree().create_timer(1.5).timeout; print("SCROLL pitch .12 -> ", snappedf(player.pitch, .01), " (expected .34) mouse grabbed: ", Input.mouse_mode == Input.MOUSE_MODE_CAPTURED); get_tree().quit()
func _tap(k: Key) -> void: _press(k, true); await get_tree().process_frame; _press(k, false); await get_tree().process_frame
func _keep(path: String) -> void:
	RenderingServer.render_loop_enabled = true; await get_tree().process_frame; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(path); RenderingServer.render_loop_enabled = false
func _stops(dir: String) -> void:                                    # what a visitor sees on arriving at each stop, a third and two thirds in. STOPS_PART=0-6 for a share
	var part := OS.get_environment("STOPS_PART").split("-", false); tour.begin(); tour.set_process(false); hud.set_process(false); show_.running = false; player.active = false; tour.cap.visible = false
	var us: Array[float] = [.3, .6]; if OS.get_environment("STOPS_U"): us.assign(Array(OS.get_environment("STOPS_U").split(",")).map(func(q: String) -> float: return q.to_float()))
	for i in range(int(part[0]), int(part[1]) + 1):
		tour.now = i; tour.place(0); player.cam.rotation = Vector3(player.pitch, player.yaw, 0); RenderingServer.global_shader_parameter_set("player_pos", player.position); show_.last = INF
		for u: float in us:
			show_.T = tour.stops[i].a + u if u > 1.0 else lerpf(tour.stops[i].a, tour.stops[i].b, u); show_.apply()      # above 1 = seconds
			if OS.get_environment("STOPS_HIT"): show_.hit = tour.stops[i].a + Cuts.HIT.get(tour.stops[i].year, 10.0); show_.T = show_.hit + u; show_.apply()
			if OS.get_environment("STOPS_FILM"): crowd.floor_(1.0); tour.film_()
			for j in 2: await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/s%02d_%d.png" % [dir, i, roundi(u * 10)])
	get_tree().quit()
func _teaser(dir: String) -> void:                                    # TEASER=folder  TEASER_SHOTS=0,3  TEASER_STEP=20 (only every 20th frame, to check framing). Shots and words: tools/teaser.json
	var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://") + "../tools/teaser.json")); var tall := get_viewport().get_visible_rect().size.y > get_viewport().get_visible_rect().size.x; var step := maxi(int(OS.get_environment("TEASER_STEP")), 1)
	while not hud.ready_: await get_tree().process_frame
	tour.test = true; tour.begin(); tour.visible = false; tour.set_process(false); hud.set_process(false); hud.visible = false; show_.running = false; player.active = false; hud.set_level(0); crowd.floor_(1.0); var V := func(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
	for k in OS.get_environment("TEASER_SHOTS").split(","):
		var c: Dictionary = J.shots[int(k)]; await bring(c.year); var s := tour.at_(c.year); tour.now = tour.stops.find(s); var n := roundi(c.len * 30.0); var cam: Array = c.tall if tall else c.wide
		for f in range(-12, n):
			if f > 0 and f % step: continue
			show_.last = s.b; show_.hit = s.a + Cuts.HIT.get(c.year, 10.0); show_.T = s.a + c.at + maxi(f, 0) / 30.0 * c.get("speed", 1.0); show_.apply(); tour.aim(Cuts.pose([cam[0], V.call(cam[1]), V.call(cam[2]), V.call(cam[3]), V.call(cam[4]), cam[5]], maxf(f, 0) / n, show_, show_.T)); await RenderingServer.frame_post_draw
			if f >= 0: get_viewport().get_texture().get_image().save_jpg("%s/%s_%04d.jpg" % [dir, k.pad_zeros(2), f], .96)
	get_tree().quit()
func _film(q: PackedStringArray) -> void:                             # FILM=year:first:last:folder  saves one show as frames, 24 a second, for the film the web page plays while the 3D loads (tools/film.sh)
	while not hud.ready_: await get_tree().process_frame
	await bring(q[0]); for k in 20: await get_tree().process_frame
	tour.test = true; tour.begin(); tour.visible = false; tour.set_process(false); hud.set_process(false); hud.visible = false; tour.veil.color.a = 0.0; tour.board.modulate.a = 0.0; tour.cap.visible = false; tour.opening = false; show_.running = false; player.active = false; hud.set_level(0); crowd.floor_(1.0)
	var step := maxi(int(OS.get_environment("FILM_STEP")), 1)
	for i in tour.stops.size():
		if tour.stops[i].year != q[0]: continue
		var R := []; var parts := OS.get_environment("FILM_PARTS")             # FILM_PARTS=12-16,20-26 (seconds): only those pieces, one after another
		if parts == "": R = range(int(q[1]) - 3 * step, int(q[2]), step)
		else: for x in parts.split(","): R += range(int(float(x.get_slice("-", 0)) * 24.0), int(float(x.get_slice("-", 1)) * 24.0), step)
		for f: int in R:
			tour.now = i; var a: float = tour.stops[i].a; show_.hit = a + Cuts.HIT.get(q[0], 10.0); show_.last = tour.stops[i].b; show_.T = a + .02 + maxf(f, 0) / 24.0
			if show_.T >= tour.stops[i].b - .1: break
			show_.apply(); tour.film_(); tour.veil.color.a = 0.0; tour.board.modulate.a = 0.0; await RenderingServer.frame_post_draw
			if f >= int(q[1]): get_viewport().get_texture().get_image().save_jpg("%s/%05d.jpg" % [q[3], f], .95)
	get_tree().quit()
func _click(what: String) -> void:                                     # presses a button on screen the way a visitor does: by its words, with the mouse
	for b: Button in find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.text == what:
			for on: bool in [true, false]: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = on; e.position = get_viewport().get_final_transform() * b.get_global_rect().get_center(); e.global_position = e.position; Input.parse_input_event(e); await get_tree().process_frame
			print("NEW clicked ", what); return
	print("NEW NO BUTTON ", what)
func _check_test(dir: String) -> void:                                 # presses "Test my computer", stops one run, finishes the next
	var snap := func(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(dir + "/" + n + ".png")
	while not hud.ready_: await get_tree().process_frame
	await get_tree().create_timer(1.0).timeout; await snap.call("0_title"); await _click("Test my computer"); await get_tree().create_timer(3.0).timeout; await snap.call("1_running"); await _click("Stop the test"); while check.on or tour.busy or hud.live: await get_tree().process_frame
	await get_tree().process_frame; print("CHECK stopped, title back ", hud.card.visible, " level ", hud.level, " auto ", hud.auto); await _click("Test my computer"); await get_tree().process_frame; print("CHECK runs again ", check.on); while check.lab.is_empty(): await get_tree().process_frame
	await snap.call("2_lab"); while check.on: await get_tree().process_frame
	await get_tree().create_timer(1.0).timeout; await snap.call("3_report"); print("CHECK done level ", hud.level, " auto ", hud.auto, " crowd ", crowd.visible, " title ", hud.card.visible); get_tree().quit()
func _newcomer(dir: String) -> void:                                   # first visit, mouse and arrow keys only; keeps a picture of every screen
	var snap := func(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(dir + "/" + n + ".png")
	var wait := func(t: float) -> void: await get_tree().create_timer(t).timeout
	await wait.call(.5); await snap.call("0_loading"); while not hud.ready_: await get_tree().process_frame
	await wait.call(1.2); await snap.call("1_title"); await _click("START IN ORDER, 1995 TO 2025"); await wait.call(1.2); await snap.call("2a_open"); await wait.call(4.0); await snap.call("2b_open"); await wait.call(3.0); await snap.call("2c_open"); while tour.opening: await get_tree().process_frame
	await wait.call(1.6); await snap.call("2d_card"); while tour.busy: await get_tree().process_frame
	await wait.call(1.0); await snap.call("3_film"); await _click("Walk around"); await wait.call(.5); await snap.call("3b_floor"); var y := player.yaw
	for on: bool in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = on; e.position = Vector2(600, 260); Input.parse_input_event(e); await get_tree().process_frame
		if on: for i in 20: var m := InputEventMouseMotion.new(); m.button_mask = MOUSE_BUTTON_MASK_LEFT; m.position = Vector2(600 + i * 14, 260); m.relative = Vector2(14, 0); m.screen_relative = m.relative; Input.parse_input_event(m); await get_tree().process_frame
	await wait.call(.6); print("NEW drag turned ", snappedf(player.yaw - y, .01), " step ", tour.step); await snap.call("4_walk"); var q := player.position; _press(KEY_UP, true); await wait.call(1.6); _press(KEY_UP, false); await wait.call(.3); print("NEW walked ", snappedf(q.distance_to(player.position), .1), " step ", tour.step); await snap.call("5_done")
	_press(KEY_LEFT, true); await wait.call(.9); _press(KEY_LEFT, false); await wait.call(.3); await snap.call("6_away"); await _click("Pause"); await wait.call(.5); await snap.call("7_pause"); print("NEW paused ", not show_.running); await _click("Play"); await _click("Change seat"); await wait.call(.6); await snap.call("8_view"); await _click("All shows"); await wait.call(.4); await snap.call("9_list");
	await _click("Next show"); await wait.call(1.6); await snap.call("d_next"); while tour.busy: await get_tree().process_frame
	await wait.call(2.0); await snap.call("e_show"); print("NEW now at ", tour.stops[tour.now].title, " live ", tour.live); get_tree().quit()
func hud_text(s: String, size: int, col: Color) -> Label: return hud.text(s, size, col)
func _tourtest() -> void:                                              # drives the visit with real key presses
	tour.begin(); await get_tree().create_timer(.3).timeout; print("TOUR stops ", tour.stops.size(), " start ", tour.stops[tour.now].title)
	var part := OS.get_environment("TOUR_PART").split("-", false)            # e.g. 0-9: only the stops after these numbers, so halves can run side by side
	if part.size() == 2 and int(part[0]) > 0: tour.go(int(part[0]))
	while tour.busy: await get_tree().process_frame
	for i in (0 if OS.get_environment("SHOT_ONLY") else int(part[1]) - int(part[0]) + 1 if part.size() == 2 else tour.stops.size()):
		var was := tour.now; await _tap(KEY_N)
		if tour.ps.visible: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("user://note.png"); print("TOUR note shown after ", tour.stops[was].title); await get_tree().create_timer(1.7).timeout; await _tap(KEY_N); print("TOUR back to the choices ", not tour.live and hud.card.visible and not tour.ps.visible); hud.card.visible = false; player.active = true; tour.live = true; tour.go(0)
		while tour.busy: await get_tree().process_frame
		var s: Dictionary = tour.stops[tour.now]; var others := []
		for x in show_.extra: if x.visible: others.append(x.title)
		print("TOUR ", s.year, " ", s.title, " ok=", tour.now == (was + 1) % tour.stops.size() and show_.T >= s.a and show_.T < s.b and crowd.is_visible_in_tree() == (s.title != "Before doors") and (show_.arena.beam_mat.get_shader_parameter("gain") > .5) == (s.title != "Before doors"), " len ", snappedf(s.b - s.a, .1), " whale ", show_.built.has("April 2022") and show_.ocean.whale.visible, " dog ", show_.dog.visible, " carts ", show_.golf.visible, " hendge ", show_.hendge.visible, " later ", others)
	await _tap(KEY_SPACE); var t0 := show_.T; await get_tree().create_timer(.6).timeout; print("TOUR freeze holds ", is_equal_approx(t0, show_.T)); await _tap(KEY_SPACE)
	show_.T = tour.stops[tour.now].b - .3; await get_tree().create_timer(3.0).timeout; print("TOUR moves on ", tour.now)
	for i in 5: await _tap(KEY_V); print("TOUR view ", Tour.VIEWS[tour.view][0], " at ", player.position.snapped(Vector3.ONE * .1))
	for i in 3: await _tap(KEY_C); print("TOUR crowd ", Tour.FILL[tour.fill][0])
	await _tap(KEY_TAB); print("TOUR list open ", tour.menu.visible, " rows ", tour.rows.size(), " height ", tour.menu.size.y); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("user://menu.png"); print(ProjectSettings.globalize_path("user://menu.png")); get_tree().quit()
func _perf() -> void:                                                 # what each stop asks of the computer from where the visitor arrives: script time, triangles, draw calls
	tour.begin(); hud.set_process(false); tour.set_process(false); show_.running = false; player.active = false; await get_tree().process_frame; var q := int(OS.get_environment("PERF_LEVEL")); if q > 0: hud.set_level(q)
	var only := OS.get_environment("PERF_YEARS").split(",", false)
	for s: Dictionary in tour.stops:
		if not only.is_empty() and not s.year in only: continue
		show_.last = s.b; player.position = s.from; player.cam.global_position = s.from + Vector3(0, 1.68, 0); player.cam.look_at(s.at); RenderingServer.global_shader_parameter_set("player_pos", s.from); var tot := 0.0; var top := 0.0
		for i in 60: show_.T = lerpf(s.a + .5, s.b - .5, i / 59.0); var t0 := Time.get_ticks_usec(); show_.apply(); var d := (Time.get_ticks_usec() - t0) / 1000.0; tot += d / 60; top = maxf(top, d)
		show_.T = lerpf(s.a, s.b, .5); show_.apply(); var F := []
		for i in 4: var t1 := Time.get_ticks_usec(); RenderingServer.force_draw(); F.append((Time.get_ticks_usec() - t1) / 1000)
		await get_tree().process_frame; await RenderingServer.frame_post_draw; print("PERF %-11s first frame %d ms, then %d  script %.2f ms (most %.2f)  tris %dk  draws %d  objects %d" % [s.year, F[0], F[3], tot, top, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)])
	get_tree().quit()
func _ablate() -> void:                                               # which part of the picture costs what: each is switched off in turn
	tour.begin(); hud.set_process(false); tour.set_process(false); show_.running = false; player.active = false; await get_tree().process_frame
	var T := func() -> int:
		for i in 2: RenderingServer.force_draw()
		var t := Time.get_ticks_usec(); for i in 3: RenderingServer.force_draw()
		return int((Time.get_ticks_usec() - t) / 3000.0)
	for s: Dictionary in tour.stops:
		if not s.year in OS.get_environment("STOPS").split(","): continue
		show_.last = s.b; show_.T = lerpf(s.a, s.b, .5); player.position = s.from; player.cam.global_position = s.from + Vector3(0, 1.68, 0); player.cam.look_at(s.at); show_.apply(); await get_tree().process_frame; var r := {all = T.call()}
		crowd.visible = false; r.no_crowd = T.call(); crowd.visible = true
		for n: Array in crowd.nodes: n[0].visible = not n[4]
		r.no_seats = T.call(); for n: Array in crowd.nodes: n[0].visible = n[4]
		r.no_floor = T.call(); for n: Array in crowd.nodes: n[0].visible = true
		var B := show_.arena.find_children("*", "MultiMeshInstance3D", true, false).filter(func(n: Node) -> bool: return n.material_override == show_.arena.beam_mat); for n in B: n.visible = false
		r.no_beams = T.call(); for n in B: n.visible = true
		env.glow_enabled = false; r.no_glow = T.call(); env.glow_enabled = true; get_viewport().msaa_3d = Viewport.MSAA_DISABLED; r.no_msaa = T.call(); get_viewport().msaa_3d = Viewport.MSAA_2X
		show_.stage_lights[0].shadow_enabled = false; r.no_shadow = T.call(); show_.stage_lights[0].shadow_enabled = true
		var L := find_children("*", "Light3D", true, false).filter(func(l: Node) -> bool: return l.visible); for l in L: l.visible = false
		r.no_lights = T.call(); for l in L: l.visible = true
		show_.arena.visible = false; r.no_arena = T.call(); show_.arena.visible = true; get_viewport().scaling_3d_scale = .5; r.half_size = T.call(); get_viewport().scaling_3d_scale = 1.0; print("ABLATE ", s.year, " ", r, " beams ", B.size(), " lights ", L.size())
	get_tree().quit()
func _shots(dir: String) -> void:
	player.active = false; show_.running = false; var v := get_viewport()
	var film := OS.get_environment("SHOT_FILM").split(",", false)            # shot:first frame:last frame, 15 a second round the shot's moment, to look at movement
	for part in film:
		var q := part.split(":"); var f: Array = (SHOTS[q[0]] if q[0] in SHOTS else SHOTS2[q[0]]).duplicate(); var a := int(q[1]); var b := int(q[2])
		if f.size() > 4: f[3] = show_.extra[f[3]].START + f[4]
		elif f[3] > Show.NEW: f[3] += Show.LATER
		var to: Vector3 = f[1] if f[1] != Vector3.ZERO else show_.ocean.pos; crowd.floor_(1.0)
		for i in range(a, b + 1):
			var eye: Vector3 = f[0].lerp(to, .05 * smoothstep(0.0, 1.0, float(i - a) / maxf(b - a, 1)))
			show_.T = f[3] + i / 15.0; player.position = Vector3(eye.x, 0, eye.z); player.cam.global_position = eye; show_.apply(); player.cam.look_at(to if f[1] != Vector3.ZERO else show_.ocean.pos); player.cam.fov = f[2]; RenderingServer.global_shader_parameter_set("player_pos", eye - Vector3(0, 1.68, 0))
			for k in (3 if i == a else 1): await get_tree().process_frame
			await RenderingServer.frame_post_draw; v.get_texture().get_image().save_jpg("%s/%s_%04d.jpg" % [dir, q[0], i - a], .92)
	if film.size() > 0: get_tree().quit(); return
	var only := OS.get_environment("SHOT_ONLY")
	for k: String in SHOTS.keys() + SHOTS2.keys():
		if only and not k in only.split(","): continue
		var s: Array = (SHOTS[k] if k in SHOTS else SHOTS2[k]).duplicate()
		if s.size() > 4: s[3] = show_.extra[s[3]].START + s[4]
		elif s[3] > Show.NEW: s[3] += Show.LATER                            # listed as if the later productions took no time
		crowd.floor_(0.38 if k.begins_with("tour") else 1.0)
		if k == "cart_fish":
			s[3] = 150.0; while show_.golf.pose(2, s[3]).origin.distance_to(Vector3(2.4, 1.9, -18.35)) > .35: s[3] += .02
			s[1] = show_.golf.pose(2, s[3]).origin + Vector3(0, 1.0, 0)
		player.cam.near = 9.0 if k == "roof_photo" else .08
		show_.T = s[3]; player.position = Vector3(s[0].x, 0, s[0].z); player.cam.global_position = s[0]; show_.apply(); player.cam.look_at(s[1] if s[1] != Vector3.ZERO else (show_.ocean.pod[0].position if k == "dolphins" else show_.ocean.pos)); player.cam.fov = s[2]; look.aim(float(OS.get_environment("LENS")) if OS.has_environment("LENS") else (s[0] as Vector3).distance_to(s[1]) if s[1] != Vector3.ZERO else 20.0, 1.0 if not OS.has_environment("NO_LENS") else 0.0); RenderingServer.global_shader_parameter_set("player_pos", s[0] - Vector3(0, 1.68, 0))
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw; v.get_texture().get_image().save_png(dir + "/" + k + ".png")
		print(k, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	get_tree().quit()
