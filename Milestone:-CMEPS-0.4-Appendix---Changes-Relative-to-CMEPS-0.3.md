This is an incremental release (CMEPS 0.4) of CMEPS with the following differences compared to [CMEPS 0.3](https://github.com/ESCOMP/UFSCOMP/wiki/Milestone:-CMEPS-0.3):

**Code Changes:**

* The FV3GFS namelist is properly handled by CIME with support for changing PET layout and write component tasks. Several PET layout configuration have been verified to run on the supported platforms.

**Namelist Changes:**

* **FV3GFS:**
  
  *  _h2o\_phys_ namelist option is changed from .false. to .true. to be consistent with NEMS-BM1 runs (it requires additional input file, global_h2oprdlos.f77).

**Others:**

  * An initial performance [timing table](https://github.com/ESCOMP/UFSCOMP/wiki/Timing-Tables) was created including sample timings on NCAR's Cheyenne and TACC's Stampede2 using different PET layouts.