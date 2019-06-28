begin
  ;--- parameters ---
  date1 = 2012010500 ; the date to create plot
  variable = "taux" ; variable that is used to create plot (options: SST, speed, mld, taux, tauy)
  basedir = "/scratch/01118/tg803972" ; scratch folder that stores the run

  ;--- calculate dt ---
  dt_adjusted = False
  dt = ((date1-(date1/100)*100)*3600)-3*3600
  if (dt .lt. 0.0) then
    dt = 86400+dt
    dt_adjusted = True
  end if
  print("dt = "+dt)

  ;--- datasets ---
  if (any(variable .eq. (/ "SST", "speed", "mld" /))) then
    key = ".sfc._"
  else
    key = ".frc._"
  end if
  dsets = (/ (/ "CMEPS-REF   ", basedir+"/ufs.s2s.c384_t025.jan.jun26.ref/run"   , key /), \
             (/ "CMEPS-TAU_50", basedir+"/ufs.s2s.c384_t025.jan.jun26.tau_50/run", key /) /)
  ndsets = dimsizes(dsets(:,0))

  ;--- loop over files and process data ---
  do i = 0, ndsets-1 
    ;--- find file ---    
    yyyymmdd = date1/100
    if (dt_adjusted) then
      yy = yyyymmdd/10000
      mm = (yyyymmdd-(yy*10000))/100
      dd = yyyymmdd-(yyyymmdd/100)*100
      if (dd .eq. 1) then
        dinm = days_in_month(yy, mm-1)
        yyyymmdd = yy*10000+(mm-1)*100+dinm 
      else
        yyyymmdd = yyyymmdd-1
      end if
    end if
    yyyymmdd_str = str_join(str_split_by_length(tostring(yyyymmdd), (/ 4, 2, 2 /)), "_")
    ifile = systemfunc("ls -al "+dsets(i,1)+"/*"+key+"*"+yyyymmdd_str+"_"+dt+".nc | awk "+str_get_sq()+"{print $9}"+str_get_sq())
    print("Processing "+dsets(i,0)+" "+ifile)

    ;--- read file ---
    nc = addfile(ifile(0), "r")

    ;--- create temporary variable ---
    if (i .eq. 0) then 
      nx = dimsizes(nc->xh)
      ny = dimsizes(nc->yh)
      data = new((/ ndsets, ny, nx /), "float")
    end if    

    ;--- read data ---
    data(i,:,:) = (/ nc->$variable$(0,:,:) /)
    print("Global Min = "+min(data(i,:,:))+" and Max = "+max(data(i,:,:))+" for "+variable)
  end do

  ;--- add dimensions to temporary variables ---
  data!0 = "dsets"
  data&dsets = dsets(:,0)
  data!1 = "lat"
  data!2 = "lon"
  data&lat = nc->yh
  data&lon = nc->xh

  ;--- plot ---
  wks_type = "newpdf"
  wks = gsn_open_wks(wks_type, "plot_2d_ocean_"+variable)  
  gsn_define_colormap(wks, "BlGrYeOrReVi200")

  res = True
  res@gsnFrame = False
  res@cnFillOn = True
  res@mpFillOn = False 
  res@cnMissingValFillColor = "gray70"
  res@mpOutlineOn = False
  res@cnLinesOn = False
  res@cnLineLabelsOn = False
  res@cnLevelSelectionMode = "ExplicitLevels"
  res@tmYLOn = False
  res@tmYLLabelsOn = False
  res@tmYROn = False
  res@tmYRLabelsOn = False
  res@tmXBOn = False
  res@tmXBLabelsOn = False
  res@tmXTOn = False
  res@tmXTLabelsOn = False
  res@lbLabelBarOn = False
  res@gsnLeftString = ""
  res@gsnRightString = ""
  res@vpHeightF = 0.25
  res@mpDataBaseVersion = "LowRes" 
  res@trGridType = "TriangularMesh"
  res@cnFillMode = "RasterFill"
  if (variable .eq. "SST") then
    res@cnLevels = ispan(0,32,2)
  end if
  if (variable .eq. "speed") then
    res@cnLevels = fspan(0,1,21)
  end if
  if (variable .eq. "mld") then
    res@cnLevels = fspan(0,200,21)
  end if
  if (any(variable .eq. (/ "taux", "tauy" /))) then
    res@cnLevels = fspan(-0.5,0.5,21)
  end if

  ;--- plot it ---
  res@vpXF = 0.1
  res@vpYF = 0.9   
  plot = gsn_csm_contour_map(wks, data(0,:,:), res)

  res@vpXF = 0.1
  res@vpYF = 0.65    
  res@lbLabelBarOn = True
  res@lbOrientation = "horizontal"
  res@lbLabelPosition = "Bottom"
  res@pmLabelBarOrthogonalPosF = 0.05
  res@pmLabelBarWidthF = 0.45
  res@pmLabelBarHeightF = 0.02
  plot = gsn_csm_contour_map(wks, data(1,:,:), res)
  delete(res@cnLevels)

  res@vpXF = 0.1
  res@vpYF = 0.35
  if (variable .eq. "SST") then
    res@cnLevels = fspan(-1,1,21)
  end if
  if (variable .eq. "speed") then
    res@cnLevels = fspan(-0.25,0.25,21)
  end if
  if (variable .eq. "mld") then
    res@cnLevels = fspan(-25,25,21)
  end if
  if (any(variable .eq. (/ "taux", "tauy" /))) then
    res@cnLevels = fspan(-0.25,0.25,21)
  end if
  gsn_define_colormap(wks, "MPL_bwr")
  diff = data(1,:,:)
  diff = data(1,:,:)-data(0,:,:)
  plot = gsn_csm_contour_map(wks, diff, res)

  ;--- add title ---
  res_text = True
  res_text@txFontColor = "black"
  res_text@txFontHeightF = 0.01
  res_text@txJust = "CenterCenter"
  res_text@txAngleF = 90

  y = 0.8
  do i = 0, ndsets-1
    y = y-tofloat(i)*res@vpHeightF
    gsn_text_ndc(wks, dsets(i,0), 0.24, y, res_text)    
  end do
  diff_str = dsets(1,0)+" - "+dsets(0,0)
  gsn_text_ndc(wks, diff_str, 0.24, y-res@vpHeightF-0.07, res_text)

  ;--- add date ---
  res_text@txAngleF = 0
  gsn_text_ndc(wks, tostring(date1), 0.26+res@vpHeightF, 0.91, res_text)

  frame(wks)
end
