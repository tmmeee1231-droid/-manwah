#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "ManwEnergyProjectile.generated.h"

class USphereComponent;
class UProjectileMovementComponent;
class UStaticMeshComponent;

UCLASS()
class MANWDRAGONWARRIORS_API AManwEnergyProjectile : public AActor
{
    GENERATED_BODY()

public:
    AManwEnergyProjectile();

    void SetProjectileSpeed(float NewSpeed);

protected:
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Components")
    TObjectPtr<USphereComponent> Collision;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Components")
    TObjectPtr<UStaticMeshComponent> Visual;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Components")
    TObjectPtr<UProjectileMovementComponent> ProjectileMovement;

    UFUNCTION()
    void HandleHit(UPrimitiveComponent* HitComponent, AActor* OtherActor,
        UPrimitiveComponent* OtherComponent, FVector NormalImpulse,
        const FHitResult& Hit);
};