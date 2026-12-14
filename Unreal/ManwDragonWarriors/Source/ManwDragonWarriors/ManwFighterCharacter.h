#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "ManwFighterCharacter.generated.h"

class USpringArmComponent;
class UCameraComponent;
class AManwEnergyProjectile;

UCLASS()
class MANWDRAGONWARRIORS_API AManwFighterCharacter : public ACharacter
{
    GENERATED_BODY()

public:
    AManwFighterCharacter();

    UFUNCTION(BlueprintCallable, Category="MANW|Movement")
    void MoveForward(float Value);

    UFUNCTION(BlueprintCallable, Category="MANW|Movement")
    void MoveRight(float Value);

    UFUNCTION(BlueprintCallable, Category="MANW|Movement")
    void TurnCamera(float Value);

    UFUNCTION(BlueprintCallable, Category="MANW|Movement")
    void LookCamera(float Value);

    UFUNCTION(BlueprintCallable, Category="MANW|Flight")
    void ToggleFlight();

    UFUNCTION(BlueprintCallable, Category="MANW|Combat")
    void FireEnergyProjectile();

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="MANW|Combat")
    TSubclassOf<AManwEnergyProjectile> EnergyProjectileClass;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="MANW|Flight", meta=(ClampMin="100.0"))
    float FlightSpeed = 1400.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="MANW|Combat", meta=(ClampMin="100.0"))
    float ProjectileSpeed = 2600.0f;

protected:
    virtual void BeginPlay() override;

private:
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Camera", meta=(AllowPrivateAccess="true"))
    TObjectPtr<USpringArmComponent> CameraBoom;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Camera", meta=(AllowPrivateAccess="true"))
    TObjectPtr<UCameraComponent> FollowCamera;

    bool bIsFlying = false;
};