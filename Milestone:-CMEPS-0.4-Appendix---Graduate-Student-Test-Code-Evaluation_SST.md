## Test I: Modifying SST provided by the ocean component

### Test Description

This test assesses how easy it is to modify source code to perform a sensitivity test. The sea surface temperature (SST) which is provided by the ocean model component (MOM6) to other system components, will be increased by 2&deg;C by modifying a specific source file in the ocean model "cap". 

The term "cap" is used because it is a small software layer that sits on top of model code, making calls into it and exposing model data structures in a standard way. 

As a result of the increased SST provided by MOM ocean model, the surface heat flux components (expecially latent heat flux, or evaporation from the ocean surface) in the surface boundary will change and impact the model results. The changes in the model result will not be same for all regions due to the local effects (e.g. lattitude, distance to the ocean), two-way feedback mechanism between atmosphere-ocean and ice-ocean components and their non-linear interaction. 

In order to perform the test, the model is run without the modification for 5 days, and then the output is compared to the output from the same configuration with the increased SST. As described on the CMPES 0.4 milestone page, both runs are performed by running the cold start sequence for one hour first, and then using the mediator restart option (MEDIATOR_READ_RESTART=TRUE) to run the warm start sequence for 5 days.

**Note:** The January 2012 initial condition is the default and is used in the rest of the document. 

### Performing the Test

Please refer to [Build and Run section](https://github.com/ESCOMP/UFSCOMP/wiki/Milestone:-CMEPS-0.4#download-build-and-run) on CMEPS 0.4 milestone page for specific instructions.

To perform this test, you will need:
* an account on either theia, cheyenne, or Stampede2 computers and an allocation where you can charge the runs.
* a [GitHub](https://github.com) account and permission to access the FV3GFS repository, as explained in the Download, Build, and Run section.

#### Perform a 5-day run with the default configuration.
**1.** Create a new case called "REF" and perform a run following the instructions on the Download, Build and Run page. 

**2.** The results of the simulation can be checked quicky with the methods explained in the [Alternative Method to Analyze Data](https://github.com/ESCOMP/UFSCOMP/wiki/Milestone:-CMEPS-0.4-Appendix---Graduate-Student-Test-Code-Evaluation_SST#alternative-method-to-analyze-data) section.

#### Perform a 5-day run with modified SST.

**1.** Create a new case called "SST\_2".

**2.** Goto case directory and copy MOM cap methods file to the SourceMods directory.

```
$ cd ufs.s2s.c384_t025.sst_2
$ cp ../../../components/mom/./MOM6/config_src/nuopc_driver/mom_cap_methods.F90 SourceMods/src.mom/.
```

**3.** Next the SST will be modified in the MOM6 cap. *Documentation for the MOM6 cap* shows the complete list of export fields from that component, including SST. To expedite the modification, the specific changes that need to be made are outlined below.
 
Edit the _mom\_cap\_methods.F90_ file under _SourceMods/src.mom_ directory and modify the SST variable as shown. The lines with + show added code and the lines with ! show modified code.

   
**diff command output:**
   
```diff
*** ../../../components/mom/./MOM6/config_src/nuopc_driver/mom_cap_methods.F90	2019-06-26 10:38:40.000000000 -0500
--- SourceMods/src.mom/mom_cap_methods.F90	2019-06-26 15:24:45.000000000 -0500
***************
*** 374,379 ****
--- 374,380 ----
      real                            :: inv_dt_int  !< The inverse of coupling time interval in s-1.
A simple alternative way to look at the difference is to use the combination of [netCDF Operators (NCO)](http://nco.sourceforge.net) and [Ncview](http://meteora.ucsd.edu/~pierce/ncview_home_page.html). To use those tools, following modules need to be loaded.

```
# On Cheyenne: 
module load nco/4.7.9
module load ncview/2.1.7
# On Stampede2:
module load nco/4.6.9
module load hdf5 udunits ncview/2.1.7
# On Theia:
module load intel
module load nco
module load ncview
```

Then, NCO (ncdiff command) can be used to calculate difference between two different NetCDF file.

```
ncdiff /scratch/01118/tg803972/ufs.s2s.c384_t025.sst_2/run/ufs.s2s.c384_t025.sst_2.mom6.sfc._2012_01_04_75600.nc /scratch/01118/tg803972/ufs.s2s.c384_t025.jan.ref/run/ufs.s2s.c384_t025.jan.ref.mom6.sfc._2012_01_04_75600.nc diff.nc
```

and the result file (_diff.nc_) can be visualized by ncview

```
# Do not forget to use -X option when you login using ssh to forward X-window
ncview diff.nc
```

if you get error like following when you run ncview command just log out and log in again,

```
Copyright (C) 1993 through 2015, David W. Pierce
Ncview comes with ABSOLUTELY NO WARRANTY; for details type `ncview -w'.
This is free software licensed under the Gnu General Public License version 3; type `ncview -c' for redistribution details.

Note: could not open file /home1/01118/tg803972/.ncviewrc for reading
Error: Can't open display: localhost:58.0
```

a simple output of ncview command can be seen as following,

| Screenshot of ncview |
|:-:|
| <img src="images/cmeps_v0.4/screen_shot_tutorial_2_a.png"> |


This alternative method can be applied to any other pair of NetCDF files to look at different datasets and variables, which is not supported by given NCL script. It is also possible to modify NCL scripts to do that but it requires experience in programming and NCL scripting.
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
$ ./xmlchange USER_REQUESTED_WALLTIME=00:30:00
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

| Screenshot for directory structure of after 1-hour successful run | 
|:-:|
| <img src="images/cmeps_v0.4/screen_shot_download_build_run_d.png"> |

**7.** After successful cold start run, 5-days warm start run can be submitted with following command.

```
$ ./xmlchange MEDIATOR_READ_RESTART=TRUE
$ ./xmlchange STOP_OPTION=ndays
$ ./xmlchange STOP_N=5
$ ./xmlchange JOB_WALLCLOCK_TIME=03:00:00
$ ./xmlchange USER_REQUESTED_WALLTIME=03:00:00
$ ./case.submit
```

### Looking at Outputs

As a result of the modified SST field, the surface flux components over the ocean (especially latent heat flux) is modified and it leads to the change in the planetary boundary layer ([PBL](https://opensky.ucar.edu/islandora/object/technotes%3A537)). The effect of the modified SST growth in time and start to dominate the solution of the modeling system. 

As a part of the tutorial, the atmospheric model output will be examined briefly to reveal the effect of the modified SST.

**Alternative 1:**

A simple way to look at the difference is to use the combination of [netCDF Operators (NCO)](http://nco.sourceforge.net) and [Ncview](http://meteora.ucsd.edu/~pierce/ncview_home_page.html). To use those tools, following modules need to be loaded.

```
# On Cheyenne: 
module load nco/4.7.9
module load ncview/2.1.7
# On Stampede2:
module load nco/4.6.9
module load hdf5 udunits ncview/2.1.7
# On Theia:
module load intel
module load nco
module load ncview
```

Then, NCO (ncdiff command) can be used to calculate difference between two different NetCDF file.

```
ncdiff /scratch/01118/tg803972/ufs.s2s.c384_t025.sst_2/run/ufs.s2s.c384_t025.sst_2.mom6.sfc._2012_01_04_75600.nc /scratch/01118/tg803972/ufs.s2s.c384_t025.jan.ref/run/ufs.s2s.c384_t025.jan.ref.mom6.sfc._2012_01_04_75600.nc diff.nc
```

and the result file (_diff.nc_) can be visualized by ncview

```
# Do not forget to use -X option when you login using ssh to forward X-window
ncview diff.nc
```

if you get error like following when you run ncview command just log out and log in again,

```
Copyright (C) 1993 through 2015, David W. Pierce
Ncview comes with ABSOLUTELY NO WARRANTY; for details type `ncview -w'.
This is free software licensed under the Gnu General Public License version 3; type `ncview -c' for redistribution details.

Note: could not open file /home1/01118/tg803972/.ncviewrc for reading
Error: Can't open display: localhost:58.0
```

a simple output of ncview command can be seen as following,

| Screenshot of ncview |
|:-:|
| <img src="images/cmeps_v0.4/screen_shot_tutorial_2_a.png"> |


This alternative method can be applied to any other pair of NetCDF files to look at different datasets and variables, which is not supported by given NCL script. It is also possible to modify NCL scripts to do that but it requires experience in programming and NCL scripting.

**Alternative 2:**

In FV3GFS, the surface variables are stored in the files with _sfcf_ prefix and they are written as hourly interval for first 12-hours of simulation and 3-hourly interval in the rest. In addition, each time step is stored in a separate file. This data output behavior is controlled with the FV3GFS namelist file called (_input.nml_ and _diag.table_) and can be modified to get desired output.

In this analysis, the latent heat flux from atmospheric model output will be processed. For this purpose, NCAR Command Language ([NCL](https://www.ncl.ucar.edu)) can be used. The simple NCL scripts that could be used to create 2d spatial difference plot can be downloaded from **[here](files/cmeps_v0.4/plot_2d_atmos.ncl)**. 


The script needs to be slightly modified to create latent heat plot. In this case, it is required to edit _parameters_ section of the script (_plot\_2d\_atmos.ncl_) first as following,

```
...
  time_step = 120 ; time step to create plot (in hours)
  variable = "lhtfl_ave" ; variable that is used to create plot (options: lhtfl_ave, tprcp)
  basedir = "/scratch/01118/tg803972" ; scratch folder that stores the run
...  
```

In this case, the _time\_step_ parameter indicates the time step (in hours) to create plot. In this example, it is set to _120_ (end of the 5-days simulation) but it could be changed to analyze other dates (see the run directory for the list of available time steps). _lhtfl\_ave_ is selected as a **_variable_** to create plot but it is also possible select other variables if they are defined in the NCL script. Lastly, **_basedir_** need to be changed to point **_SCRATCH_** directory that stores the simulation results. **This directory will be different and needs to be changed in your case.** Note that NCL script automatically selects the correct file based on the selected option in the _parameters_ section.

Then, case names must be changed in the _dataset_ section. The default script uses _ufs.s2s.c384_t025.jan.jun26.ref_ as a nem for REF and _ufs.s2s.c384_t025.jan.jun26.sst\_2_ for SST_2 simulations but these might be changed to case names used in the simulations.   

```
...
  dsets = (/ (/ "CMEPS-REF  ", basedir+"/ufs.s2s.c384_t025.jan.jun26.ref/run"   /), \
             (/ "CMEPS-SST_2", basedir+"/ufs.s2s.c384_t025.jan.jun26.sst_2/run" /) /)
... 
``` 

Then, NCL script can be run with following commands,

```
# Load NCL module 
# On Cheyenne: 
module load intel/18.0.5 ncl/6.6.2
# On Stampede2:
module load ncl_ncarg/6.3.0
# On Theia:
module load ncl

# Run the script
ncl plot_2d_atmos.ncl
```

and it will produce a pdf file (_plot\_2d\_atmos\_lhtfl\_ave.pdf_) with the output as shown in Fig. 1a.

|   |
|:-:|
| <img src="images/cmeps_v0.4/test_case_1_plot_2d_atmos_lhtfl_ave.png"> |
| *Figure 1a: Map of latent heat flux (_lhtfl\_ave_, W/m<sup>2</sup>) and the difference for July 2012 initial condition on 2012-01-05.* |


Just by changing variable name to _tprcp_ and running provided NCL script creates spatial distribution of the total precipitation and the difference between two runs (Fig. 1b).

|   |
|:-:|
| <img src="images/cmeps_v0.4/test_case_1_plot_2d_atmos_tprcp.png"> |
| *Figure 1b: Map of total precipitation (_tprcp_, mm/day) and the difference for July 2012 initial condition on 2012-01-05.* |

## Alternative Method to Analyze Data
