return { amphtankriot = {
  name                = [[Hive]],
  description         = [[Deployable Riot Swarm Missile/Torpedo Amphtank (must stop to fire)]],
  activateWhenBuilt   = true,
  acceleration        = 0.132,
  brakeRate           = 0.516,
  builder             = false,
  buildPic            = [[tankriot.png]],
  canGuard            = true,
  canMove             = true,
  canPatrol           = true,
  category            = [[HOVER]],
  collisionVolumeOffsets = [[0 3 -3]],
  collisionVolumeScales  = [[60 60 60]],
  selectionVolumeOffsets = [[0 0 -3]],
  selectionVolumeScales  = [[83 83 83]],
  selectionVolumeType    = [[ellipsoid]],
  corpse              = [[DEAD]],

  customParams        = {
    unit_class_tags = {sectiontags = "extraUnits", classtags ={"riot","antiSub"}},
    
    bait_level_default = 0,
    cus_noflashlight  = 1,
    selection_scale   = 0.92,
    set_target_range_buffer = 40,
    normaltex = [[unittextures/corbanish_normals.dds]],    
    
    
    heat_per_shot  = 0.06, -- Heat is always a number between 0 and 1
    heat_decay     = 0.10, -- Per second?
    heat_max_slow  = 0.5,
    heat_initial   = 0,
    heat_water_cool_mult = 2,
 
    outline_x = 110,
    outline_y = 110,
    outline_yoff = 13.5,
  },

  explodeAs           = [[BIG_UNITEX]],
  floater             = true,
  footprintX          = 4,
  footprintZ          = 4,
  health              = 2500,
  iconType            = [[shipriot_alt]],
  leaveTracks         = true,
  maxSlope            = 18,
  metalCost           = 500,
  movementClass       = [[HOVER4]],
  moveState           = 0,
  noAutoFire          = false,
  noChaseCategory     = [[TERRAFORM SATELLITE SUB]],
  objectName          = [[Hive.s3o]],
  script              = [[amphtankriot.lua]],
  selfDestructAs      = [[BIG_UNITEX]],
  sightDistance       = 450,
  sonarDistance       = 450,
  speed               = 69,
  trackOffset         = 8,
  trackStrength       = 10,
  trackStretch        = 1,
  trackType           = [[StdTank]],
  trackWidth          = 50,
  turnRate            = 5000, -- TODO have a look at this
  waterline           = 10,
  workerTime          = 0,

  weapons             = {

    {
      def                = [[MICROMISSILES]], -- Could be split into surface and subsurface :o
      onlyTargetCategory = [[FIXEDWING LAND SINK TURRET SHIP SWIM FLOAT GUNSHIP HOVER]],
    },

  },


  weaponDefs          = {
    
    MICROMISSILES      = {
      name                    = [[Wasp Missile Battery]],
      areaOfEffect            = 24,
      bouncerebound           = 0.5,
      bounceslip              = 0.5,
      craterBoost             = 0,
      craterMult              = 0.2,
      
      customParams        = {
        light_camera_height = 2000,
        light_radius = 200,
        
        target_painted = 1,
      },
      
      damage                  = {
        default = 50.1,
      },

      dance                   = 20,
      fireStarter             = 0.2,
      fixedLauncher           = true,
      flightTime              = 3.5,
      groundBounce            = true,
      impulseBoost            = 0,
      impulseFactor           = 0.4,
      interceptedByShieldType = 2,
      leadLimit               = 0,
      model                   = [[wep_m_ajax.s3o]],
      numbounce               = 4,
      range                   = 420, -- have a look at this vs mod etc.
      reloadtime              = 0.1+1/30,
      smokeTrail              = true,
      soundHit                = [[explosion/ex_med17]],
      soundStart              = [[weapon/missile/missile_fire10]],
      soundStartVolume        = 1.5,
      startVelocity           = 100,
      tracks                  = true,
      tolerance               = 4000,
      turnrate                = 80000,
      turret                  = true,
      waterWeapon             = true,
      weaponAcceleration      = 100,
      weaponTimer             = 0.4,
      weaponType              = [[StarburstLauncher]],
      weaponVelocity          = 1600,
      wobble                  = 30000
    },
    
    
  },


  featureDefs         = {

    DEAD  = {
      blocking         = true,
      featureDead      = [[HEAP]],
      footprintX       = 3,
      footprintZ       = 3,
      object           = [[hive_wreck.dae]],
    },


    HEAP  = {
      blocking         = false,
      footprintX       = 3,
      footprintZ       = 3,
      object           = [[debris3x3a.s3o]],
    },

  },

} }
