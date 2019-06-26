## Use case I: Modifying SST provided by the ocean component

This use case aims to demostrate the simple workflow of having commonly used sensitivity simulation to understand interaction among Earth system model components by modifying sea surface temperature (SST), which is provided by ocean model component (MOM). As a part of the use case, SST value calculated by MOM ocean model is increased 2&deg;C by modifying a specific source file in the ocean model "cap". 

The term "cap" is used because it is a small software layer that sits on top of model code, making calls into it and exposing model data structures in a standard way. For more information about creating NUOPC caps in general, please see the [Building a NUOPC Model](http://www.earthsystemmodeling.org/esmf_releases/last_built/NUOPC_howtodoc/) how-to document. 

As a result of the increased SST provided by MOM ocean model, the surface heat flux components (expecially latent heat flux, or evaporation from the ocean surface) in the surface boundary will change and impact the model results. The changes in the model result will not be same for all regions due to the local effects (e.g. lattitude, distance to the ocean), two-way feedback mechanism between atmosphere-ocean and ice-ocean components and their non-linear interaction. 

**Note:** Jan initial condition is default and used in the rest of the document. If ther is a plan to run the case for other season such as Apr, Jul or Oct, then _RUN\_REFDATE_ and _RUN\_STARTDATE_, input directory and ice initial condition file need to be changed. Please refer to 0.4 milestone page for more information.

###Steps to run the model

**1.** Create a new case

```
$ cd /path/to/UFSCOMP/cime/scripts
$ ./create_newcase --compset UFS_S2S --res C384_t025 --case ufs.s2s.c384_t025.sst_2 --driver nuopc --run-unsupported
```

**2.** Goto case directory and copy MOM cap methods file to the SourceMods directory

```
$ cd ufs.s2s.c384_t025.sst_2
$ cp ../../../components/mom/./MOM6/config_src/nuopc_driver/mom_cap_methods.F90 SourceMods/src.mom/.
```

**3.** Edit _mom\_cap\_methods.F90_ file under _SourceMods/src.mom_ directory and modify SST variable as it shown below (**Note:** the line with + shows extra code and ! shows modifications)

   
**diff command output:**
   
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
   
**4.** Change model parameters to make 1-hour cold start run

```
$ ./xmlchange DOUT_S=FALSE
$ ./xmlchange STOP_N=1
$ ./xmlchange STOP_OPTION=nhours
$ ./xmlchange RUN_REFDATE=2012-01-01
$ ./xmlchange RUN_STARTDATE=2012-01-01
$ ./xmlchange JOB_WALLCLOCK_TIME=00:30:00
```

**5.** Change ice model initial condition

Add following line to _user\_nl\_cice_

```
ice_ic = "$ENV{UGCSINPUTPATH}/cice5_model.res_2012010100.nc"
```


**6.** Build and run model for 1-hour

```
$ ./case.build
$ ./case.submit
```

**7.** After successful run, the run directory looks like following

| Directory structure after 1-hour cold start run  |
|:-:|
| <img src="images/cmeps_v0.4/screen_shot_case_I_a.png"> |

**7.** Then, the 5-days warm start run can be submitted with following command.

```
$ ./xmlchange MEDIATOR_READ_RESTART=TRUE
$ ./xmlchange STOP_OPTION=ndays
$ ./xmlchange STOP_N=5
$ ./case.submit
```

## Use case II: Modifying wind stress provided by the atmosphere component

As a part of the use case, the wind stress components (taux and tauy) calculated by FV3GFS atmosphere model is decreased %50 by modifying a specific source file in the atmosphere model "cap". 



cp ../../../components/fv3/FV3GFS/atmos_model.F90 SourceMods/src.fv3gfs/.



```
*** ../../../components/fv3/FV3GFS/atmos_model.F90	2019-06-26 10:40:27.000000000 -0500
--- SourceMods/src.fv3gfs/atmos_model.F90	2019-06-26 16:16:46.000000000 -0500
***************
*** 1148,1154 ****
  ! </IN>
  !
  ! <IN NAME="timestep" TYPE="integer">
! !   An integer to indicate which timestep this routine is being called for.
  ! </IN>
  !
  subroutine atmos_data_type_chksum(id, timestep, atm)
--- 1148,1154 ----
  ! </IN>
  !
  ! <IN NAME="timestep" TYPE="integer">
! !  atmos_model.F90 An integer to indicate which timestep this routine is being called for.
  ! </IN>
  !
  subroutine atmos_data_type_chksum(id, timestep, atm)
***************
*** 1244,1250 ****
  ! gfs physics runs with r8
  !          else
  !            call ESMF_FieldGet(importFields(n),farrayPtr=datar42d,localDE=0,
! !            rc=rc)
  !            datar8=datar42d
            endif
          endif
--- 1244,1250 ----
  ! gfs physics runs with r8
  !          else
  !            call ESMF_FieldGet(importFields(n),farrayPtr=datar42d,localDE=0,
! !            rc=rcatmos_model.F90)
  !            datar8=datar42d
            endif
          endif
***************
*** 1502,1508 ****
      !--- local variables
      integer            :: j, i, ix, nb, isc, iec, jsc, jec, idx
      real(IPD_kind_phys)    :: rtime
! !
      if (mpp_pe() == mpp_root_pe()) print *,'enter setup_exportdata'
  
      isc = IPD_control%isc
--- 1502,1508 ----
      !--- local variables
      integer            :: j, i, ix, nb, isc, iec, jsc, jec, idx
      real(IPD_kind_phys)    :: rtime
! !atmos_model.F90
      if (mpp_pe() == mpp_root_pe()) print *,'enter setup_exportdata'
  
      isc = IPD_control%isc
***************
*** 1527,1533 ****
          do i=isc,iec
            nb = Atm_block%blkno(i,j)
            ix = Atm_block%ixp(i,j)
!           exportData(i,j,idx) = IPD_Data(nb)%coupling%dusfc_cpl(ix) * rtime
          enddo
        enddo
      endif
--- 1527,1533 ----
          do i=isc,iec
            nb = Atm_block%blkno(i,j)
            ix = Atm_block%ixp(i,j)
!           exportData(i,j,idx) = IPD_Data(nb)%coupling%dusfc_cpl(ix) * rtime * 0.5_IPD_kind_phys
          enddo
        enddo
      endif
***************
*** 1539,1545 ****
          do i=isc,iec
            nb = Atm_block%blkno(i,j)
            ix = Atm_block%ixp(i,j)
!           exportData(i,j,idx) = IPD_Data(nb)%coupling%dvsfc_cpl(ix) * rtime
          enddo
        enddo
      endif
--- 1539,1545 ----
          do i=isc,iec
            nb = Atm_block%blkno(i,j)
            ix = Atm_block%ixp(i,j)
!           exportData(i,j,idx) = IPD_Data(nb)%coupling%dvsfc_cpl(ix) * rtime * 0.5_IPD_kind_phys
          enddo
        enddo
      endif```