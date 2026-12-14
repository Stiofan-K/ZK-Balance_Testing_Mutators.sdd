return { amphtankskirm = {
  name                = [[Myron]],
  description         = [[Sawblade Skirmisher Amphtank]],
  acceleration        = 0.168,
  activateWhenBuilt   = true,
  brakeRate           = 0.96,
  builder             = false,
  buildPic            = [[veharty.png]],
  canGuard            = true,
  canMove             = true,
  canPatrol           = true,
  category            = [[HOVER]],
  selectionVolumeOffsets = [[0 10 -5]],
  selectionVolumeScales  = [[63 63 75]],
  selectionVolumeType    = [[ellipsoid]],
  collisionVolumeOffsets = [[0 10 -5]],
  collisionVolumeScales  = [[60 60 72]],
  collisionVolumeType    = [[ellipsoid]],
  corpse              = [[DEAD]],

  customParams        = {
    unit_class_tags = {sectiontags = "extraUnits", classtags ="skirmisher"},
    
    selection_scale   = 0.85,
    bait_level_default = 0,
    aim_lookahead      = 60,

    outline_x = 80,
    outline_y = 80,
    outline_yoff = 12.5,
    reaim_time = 1,
  },

  explodeAs           = [[BIG_UNITEX]],
  footprintX          = 3,
  footprintZ          = 3,
  floater             = true,
  health              = 900,
  highTrajectory      = 2,
  iconType            = [[shipskirm_alt]],
  leaveTracks         = true,
  maneuverleashlength = [[650]],
  maxSlope            = 18,
  maxWaterDepth       = 26,
  metalCost           = 300,
  movementClass       = [[HOVER4]],
  noAutoFire          = false,
  noChaseCategory     = [[TERRAFORM FIXEDWING SATELLITE GUNSHIP]],
  objectName          = [[myron.s3o]],
  script              = "amphtankskirm.lua",
  selfDestructAs      = [[BIG_UNITEX]],

  sfxtypes            = {

    explosiongenerators = {
      [[custom:teleport_progress]],
    },

  },
  sightDistance       = 580,
  sonarDistance       = 580,
  speed               = 50,
  trackOffset         = 6,
  trackStrength       = 5,
  trackStretch        = 1,
  trackType           = [[StdTank]],
  trackWidth          = 30,
  turninplace         = 0,
  turnRate            = 640, --NB: be wary about large turning circles wandering into HLT.
  waterline           = 12,
  workerTime          = 0,

  weapons             = {
    {
      def                = [[DISK_BOMB]],
      badTargetCategory  = [[FIXEDWING]],
      onlyTargetCategory = [[FIXEDWING LAND SINK TURRET SHIP SWIM FLOAT GUNSHIP HOVER SUB]],
    },
  },


  weaponDefs          = {
    DISK_BOMB = {
      name                    = [[Saw Disk Launcher]],
      accuracy                = 200,
      areaOfEffect            = 70,
      burnblow                = true,
      craterBoost             = 1,
      craterMult              = 0,
      cegTag                  = [[missiletrailbluebig]],

      customParams            = {
        single_hit = true
      },
      
      damage                  = {
        default = 220,
        planes  = 220,
      },
      flighttime              = 1.1,
      explosionGenerator      = [[custom:gauss_hit_l]],
      groundbounce            = 0.5,
      impulseBoost            = 0,
      impulseFactor           = 0.4,
      impactOnly              = true,
      interceptedByShieldType = 1,
      model                   = [[wep_sawgear.s3o]],
      myGravity               = 0.1,
      noExplode               = true,
      noSelfDamage            = true,
      range                   = 565,
      reloadtime              = 3,
      size                    = 10,
      smokeTrail              = false,
      soundHit                = [[weapon/gauss_hit]],
      soundHitVolume          = 4,
      soundStart              = [[weapon/missile/missile_fire3]],
      soundStartVolume        = 6,
      sprayAngle              = 500,
      startVelocity           = 545,
      tracks                  = true,
      trajectoryHeight        = 0.01,
      turnrate                = 4000,
      turret                  = true,
      waterbounce             = 1,
      weaponType              = [[MissileLauncher]],
      weaponVelocity          = 545,
    },
  },


  featureDefs         = {

    DEAD  = {
      blocking         = true,
      featureDead      = [[HEAP]],
      footprintX       = 3,
      footprintZ       = 3,
      object           = [[myron_wreck.s3o]],
    },

    HEAP  = {
      blocking         = false,
      footprintX       = 3,
      footprintZ       = 3,
      object           = [[debris3x3c.s3o]],
    },

  },

} }
