(This page is in progress...)

This milestone is a release of the Community Mediator for Earth Prediction Systems (CMEPS) that supports coupling with NOAA's FV3GFS global atmosphere model.  The release includes two compset configurations:

* F2000fv3gfs - Active atmosphere (FV3GFS) coupled to a data ocean model and Los Alamos Sea Ice (CICE5) model using prescribed ice dynamics.
* B2000fv3gfs - Active atmosphere (FV3GFS), ocean (MOM6) and sea ice (CICE5).

The workflow is provided by the Common Infrastructure for Modeling the Earth (CIME).

## Masking and Fractional Cells

### CMEPS

The Mediator maintains a set of self-consistent fractions that represent the percentage of atmosphere, land, ocean, and ice in each grid cell.  Component grids can differ, so separate sets of fractions are maintained for each grid. These fractions are:

```
afrac - fraction of atm on a grid
lfrac - fraction of lnd on a grid
ifrac - fraction of ice on a grid
ofrac - fraction of ocn on a grid
lfrin - fraction of lnd on a grid defined by the land model
ifrad - fraction of ocn on a grid at last radiation time
ofrad - fraction of ice on a grid at last radiation time
```

The set of fractions for a particular grid (such as the atmosphere grid) are maintained in a field bundle. The actual field bundles are stored in the array `FBFrac(compid)`. Using a shorthand notation, the fractions bundles are:
```
fractions_atm - fractions on the atmosphere grid (afrac, ifrac, ofrac, lfrac, lfrin)
fractions_ocn - fractions on the ocean grid (afrac, ifrac, ofrac, ifrad, ofrad)
fractions_lnd - fractions on the land grid (afrac, lfrac, lfrin)
fractions_ice - fractions on the ice grid (afrac, ifrac, ofrac)
fractions_glc - fractions on the glacier grid (gfrac, lfrac)
fractions_rof - fractions on the runoff grid (lfrac, rfrac)
```
For example, the ocean fraction on the atmosphere grid is `fractions_atm(ofrac)`.

The Mediator makes the following assumptions:
- Ocean and ice are on the same grids and have the same mask.
- The ice fraction evolves, so must be updated at runtime. The ocean fraction is the complement of the ice fraction over the region of the ocean/ice mask.
- The land fraction is static, so once initialized it never changes. 

#### Initialization of Fractions

Initialization of the fractions happens during the DataInitialize phase of the NUOPC initialization sequence. The basic procedure is:




## Flux Computation