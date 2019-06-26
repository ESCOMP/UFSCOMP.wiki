## Use case I: Modifying SST provided by the ocean component

This use case aims to demostrate the simple workflow of having commonly used sensitivity simulation to understand interaction among Earth system model components by modifying sea surface temperature (SST), which is provided by ocean model component (MOM). As a part of the use case, SST value calculated by MOM ocean model is increased 2&deg;C by modifying a specific source file in the ocean model "cap". 

The term "cap" is used because it is a small software layer that sits on top of model code, making calls into it and exposing model data structures in a standard way. For more information about creating NUOPC caps in general, please see the [Building a NUOPC Model](http://www.earthsystemmodeling.org/esmf_releases/last_built/NUOPC_howtodoc/) how-to document. 

As a result of the increased SST provided by MOM ocean model, the surface heat flux components (expecially latent heat flux, or evaporation from the ocean surface) in the surface boundary will change and impact the model results. The changes in the model result will not be same for all regions due to the local effects (e.g. lattitude, distance to the ocean), two-way feedback mechanism between atmosphere-ocean and ice-ocean components and their non-linear interaction. 

**Steps:**


**1.** Copy MOM cap methods file to the SourceMods directory ($CASEROOT environment variable represent the case directory)

   ```
   cd $CASEROOT
   cp ../../../components/mom/./MOM6/config_src/nuopc_driver/mom_cap_methods.F90 SourceMods/src.mom/.
   ```
   

**2.** Edit mom_cap.F90 file and modify SST variable as it shown a below (the line with + shows extra code)

   
   **Difference output:**
   
   ```diff
*** ../../../components/mom/./MOM6/config_src/nuopc_driver/mom_cap_methods.F90	2019-06-26 10:38:40.000000000 -0500
--- SourceMods/src.mom/mom_cap_methods.F90	2019-06-26 15:24:45.000000000 -0500
***************
*** 374,379 ****
--- 374,380 ----
      real                            :: inv_dt_int  !< The inverse of coupling time interval in s-1.
      type(ESMF_StateItem_Flag)       :: itemFlag
      real(ESMF_KIND_R8), allocatable :: omask(:,:)
+     real(ESMF_KIND_R8), allocatable :: sst_mod(:,:)
      real(ESMF_KIND_R8), allocatable :: melt_potential(:,:)
      real(ESMF_KIND_R8), allocatable :: ocz(:,:), ocm(:,:)
      real(ESMF_KIND_R8), allocatable :: ocz_rot(:,:), ocm_rot(:,:)
***************
*** 435,447 ****
      ! -------
      ! Sea surface temperature
      ! -------
      call State_SetExport(exportState, 'sea_surface_temperature', &
!          isc, iec, jsc, jec, ocean_public%t_surf, ocean_grid, rc=rc)
      if (ESMF_LogFoundError(rcToCheck=rc, msg=ESMF_LOGERR_PASSTHRU, &
           line=__LINE__, &
           file=__FILE__)) &
           return  ! bail out
  
      ! -------
      ! Sea surface salinity
      ! -------
--- 436,458 ----
      ! -------
      ! Sea surface temperature
      ! -------
+ 
+     allocate(sst_mod(isc:iec, jsc:jec))
+     do j = jsc, jec
+        do i = isc, iec
+           sst_mod(i,j) = ocean_public%t_surf(i,j)+2.0_ESMF_KIND_R8
+        end do
+     end do
+ 
      call State_SetExport(exportState, 'sea_surface_temperature', &
!          isc, iec, jsc, jec, sst_mod, ocean_grid, rc=rc)
      if (ESMF_LogFoundError(rcToCheck=rc, msg=ESMF_LOGERR_PASSTHRU, &
           line=__LINE__, &
           file=__FILE__)) &
           return  ! bail out
  
+     deallocate(sst_mod)
+ 
      ! -------
      ! Sea surface salinity
      ! -------

   ```