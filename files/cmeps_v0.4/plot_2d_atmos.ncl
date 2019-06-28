begin
  ;--- parameters ---
  time_step = 120 ; time step to create plot (in hours)
  variable = "lhtfl_ave" ; variable that is used to create plot (options: lhtfl_ave, tprcp)
  basedir = "/scratch/01118/tg803972" ; scratch folder that stores the run

  ;--- datasets ---
  dsets = (/ (/ "CMEPS-REF  ", basedir+"/ufs.s2s.c384_t025.jan.jun26.ref/run"   /), \
             (/ "CMEPS-SST_2", basedir+"/ufs.s2s.c384_t025.jan.jun26.sst_2/run" /) /)
  ndsets = dimsizes(dsets(:,0))

  ;--- loop over files and process data ---
  do i = 0, ndsets-1 
    ifile = dsets(i,1)+"/sfcf"+sprinti("%03d",time_step)+".nc"
    print("Processing "+dsets(i,0)+" "+ifile)

    ;--- read file ---
    nc = addfile(ifile(0), "r")

    ;--- create temporary variable ---
    if (i .eq. 0) then 
      dims = dimsizes(nc->grid_xt)
      nx = dims(1)
      ny = dims(0)
      data = new((/ ndsets, ny, nx /), "float")
    end if    

    ;--- read data ---
    data(i,:,:) = (/ nc->$variable$(0,:,:) /)
  
    ;--- apply unit conversion ---
    if (variable .eq. "tprcp") then
      data(i,:,:) = data(i,:,:)*86400.0
    end if

    print("Global Min = "+min(data(i,:,:))+" and Max = "+max(data(i,:,:))+" for "+variable)
  end do

  ;--- add dimensions to temporary variables ---
  data!0 = "dsets"
  data&dsets = dsets(:,0)
  data!1 = "lat"
  data!2 = "lon"
  rad2deg = 180.0/get_pi("f")
  lat1d = nc->grid_yt(:,0)
  lat1d = lat1d*rad2deg
  data&lat = lat1d
  lon1d = nc->grid_xt(0,:)
  lon1d = lon1d*rad2deg
  data&lon = lon1d

  ;--- plot ---
  wks_type = "newpdf"
  wks = gsn_open_wks(wks_type, "plot_2d_atmos_"+variable)  
  gsn_define_colormap(wks, "BlGrYeOrReVi200")

  res = True
  res@gsnFrame = False
  res@cnFillOn = True
  res@mpFillOn = False 
  res@cnMissingValFillColor = "gray70"
  res@mpOutlineOn = True ;False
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
  if (variable .eq. "lhtfl_ave") then
    res@cnLevels = fspan(-100,400,21)
  end if
  if (variable .eq. "tprcp") then
    res@cnLevels = fspan(0,10,21)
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
  if (variable .eq. "lhtfl_ave") then
    res@cnLevels = fspan(-100,100,21)
  end if
  if (variable .eq. "tprcp") then
    res@cnLevels = fspan(-5,5,21)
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
  gsn_text_ndc(wks, tostring(time_step)+"-hours", 0.26+res@vpHeightF, 0.91, res_text)

  frame(wks)
end
