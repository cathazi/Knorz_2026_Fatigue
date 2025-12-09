function MVC = util_Fatigue_MVC(force_temp)

[amp_max,amp_loc] = max(force_temp);
[~,loc_FWHM(1)] = min(abs(force_temp(1:amp_loc)-amp_max/2));
[~,loc_FWHM(2)] = min(abs(force_temp(amp_loc:end)-amp_max/2));
loc_FWHM(2) = loc_FWHM(2) + amp_loc -1;;
MVC = nanmedian(force_temp(loc_FWHM(1):loc_FWHM(2)));
