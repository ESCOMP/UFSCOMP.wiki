This page shows the output files that are expected after a 1-hour cold start run.

**FV3GFS:**

```
atmos_4xdaily.tile1.nc # 3d atmspheric variables on pressure levels for tile 1
atmos_4xdaily.tile2.nc # 3d atmspheric variables on pressure levels for tile 2
atmos_4xdaily.tile3.nc # 3d atmspheric variables on pressure levels for tile 3
atmos_4xdaily.tile4.nc # 3d atmspheric variables on pressure levels for tile 4
atmos_4xdaily.tile5.nc # 3d atmspheric variables on pressure levels for tile 5
atmos_4xdaily.tile6.nc # 3d atmspheric variables on pressure levels for tile 6
atmos_static.tile1.nc # static data related with vertical levels for tile 1
atmos_static.tile2.nc # static data related with vertical levels for tile 2
atmos_static.tile3.nc # static data related with vertical levels for tile 3
atmos_static.tile4.nc # static data related with vertical levels for tile 4
atmos_static.tile5.nc # static data related with vertical levels for tile 5
atmos_static.tile6.nc # static data related with vertical levels for tile 6
dynf000.nc # 3d regridded output (one file for each hour for first day) - inital time
dynf001.nc # 3d regridded output (one file for each hour for first day) - 1st hour
sfcf000.nc # 2d regridded output (one file for each hour for first day) - inital time
sfcf001.nc # 2d regridded output (one file for each hour for first day) - 1st hour
```

**CICE:**

After 1-hour could run, there won't be CICE output because CICE uses 6-hours interval to write output by default. The following list of files are given as an example after running a warm restart and 1 day simulation (one history file for each interval).

```
ufs.s2s.c384_t025.jan.jun10.cice.h2_06h.2012-01-01-21600.nc
ufs.s2s.c384_t025.jan.jun10.cice.h2_06h.2012-01-01-43200.nc
ufs.s2s.c384_t025.jan.jun10.cice.h2_06h.2012-01-01-64800.nc
ufs.s2s.c384_t025.jan.jun10.cice.h2_06h.2012-01-02-00000.nc
```

**MOM6:**

```
ufs.s2s.c384_t025.jan.one.hour.mom6.frc._2012_01_01_03600.nc # MOM6 forcing output
ufs.s2s.c384_t025.jan.one.hour.mom6.hmz._2012_01_01_03600.nc # MOM6 forcing output
ufs.s2s.c384_t025.jan.one.hour.mom6.prog._2012_01_01_03600.nc # MOM6 prognostic output
ufs.s2s.c384_t025.jan.one.hour.mom6.r.2012-01-01-03600.nc # MOM6 restart file (part 1) 
ufs.s2s.c384_t025.jan.one.hour.mom6.r.2012-01-01-03600_1.nc # MOM6 restart file (part 2)
ufs.s2s.c384_t025.jan.one.hour.mom6.r.2012-01-01-03600_2.nc # MOM6 restart file (part 3)
ufs.s2s.c384_t025.jan.one.hour.mom6.r.2012-01-01-03600_3.nc # MOM6 restart file (part 4)
ufs.s2s.c384_t025.jan.one.hour.mom6.r.2012-01-01-03600_4.nc # MOM6 restart file (part 5)
ufs.s2s.c384_t025.jan.one.hour.mom6.sfc._2012_01_01_03600.nc # MOM6 surface (2d) output
ufs.s2s.c384_t025.jan.one.hour.mom6.sfc.day._2012_01_01_03600.nc # MOM6 surface (2d) output (daily averages)
ufs.s2s.c384_t025.jan.one.hour.mom6.static.nc # MOM6 static variables such as bathymetry, grid information etc.
Vertical_coordinate.nc # MOM6 vertical coordinate information
```

**Mediator:**

```
ufs.s2s.c384_t025.jan.one.hour.cpl.r.2012-01-01-03600.nc # coupler restart file
```
