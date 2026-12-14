#include "ManwEnergyProjectile.h"

#include "Components/SphereComponent.h"
#include "Components/StaticMeshComponent.h"
#include "GameFramework/ProjectileMovementComponent.h"
#include "UObject/ConstructorHelpers.h"

AManwEnergyProjectile::AManwEnergyProjectile()
{
    PrimaryActorTick.bCanEverTick = false;

    Collision = CreateDefaultSubobject<USphereComponent>(TEXT("Collision"));
    Collision->InitSphereRadius(28.0f);
    Collision->SetCollisionProfileName(TEXT("BlockAllDynamic"));
    SetRootComponent(Collision);

    Visual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Visual"));
    Visual->SetupAttachment(Collision);
    Visual->SetCollisionEnabled(ECollisionEnabled::NoCollision);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> SphereMesh(
        TEXT("/Engine/BasicShapes/Sphere.Sphere"));
    if (SphereMesh.Succeeded())
    {
        Visual->SetStaticMesh(SphereMesh.Object);
        Visual->SetRelativeScale3D(FVector(0.55f));
    }

    ProjectileMovement = CreateDefaultSubobject<UProjectileMovementComponent>(TEXT("ProjectileMovement"));
    ProjectileMovement->UpdatedComponent = Collision;
    ProjectileMovement->InitialSpeed = 2600.0f;
    ProjectileMovement->MaxSpeed = 2600.0f;
    ProjectileMovement->bRotationFollowsVelocity = true;
    ProjectileMovement->ProjectileGravityScale = 0.0f;

    InitialLifeSpan = 4.0f;
    Collision->OnComponentHit.AddDynamic(this, &AManwEnergyProjectile::HandleHit);
}

void AManwEnergyProjectile::SetProjectileSpeed(float NewSpeed)
{
    if (!ProjectileMovement) return;
    ProjectileMovement->InitialSpeed = NewSpeed;
    ProjectileMovement->MaxSpeed = NewSpeed;
    ProjectileMovement->Velocity = GetActorForwardVector() * NewSpeed;
}

void AManwEnergyProjectile::HandleHit(UPrimitiveComponent* HitComponent, AActor* OtherActor,
    UPrimitiveComponent* OtherComponent, FVector NormalImpulse, const FHitResult& Hit)
{
    if (OtherActor && OtherActor != GetOwner() && OtherActor != GetInstigator())
    {
        Destroy();
    }
}