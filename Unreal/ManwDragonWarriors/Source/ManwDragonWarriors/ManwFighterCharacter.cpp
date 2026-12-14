#include "ManwFighterCharacter.h"

#include "ManwEnergyProjectile.h"
#include "Camera/CameraComponent.h"
#include "Components/CapsuleComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/SpringArmComponent.h"
#include "Kismet/GameplayStatics.h"

AManwFighterCharacter::AManwFighterCharacter()
{
    PrimaryActorTick.bCanEverTick = true;

    CameraBoom = CreateDefaultSubobject<USpringArmComponent>(TEXT("CameraBoom"));
    CameraBoom->SetupAttachment(GetRootComponent());
    CameraBoom->TargetArmLength = 420.0f;
    CameraBoom->bUsePawnControlRotation = true;
    CameraBoom->bEnableCameraLag = true;
    CameraBoom->CameraLagSpeed = 8.0f;

    FollowCamera = CreateDefaultSubobject<UCameraComponent>(TEXT("FollowCamera"));
    FollowCamera->SetupAttachment(CameraBoom, USpringArmComponent::SocketName);
    FollowCamera->bUsePawnControlRotation = false;

    bUseControllerRotationYaw = false;
    GetCharacterMovement()->bOrientRotationToMovement = true;
    GetCharacterMovement()->RotationRate = FRotator(0.0f, 620.0f, 0.0f);
    GetCharacterMovement()->MaxWalkSpeed = 650.0f;
    GetCharacterMovement()->AirControl = 0.8f;
}

void AManwFighterCharacter::BeginPlay()
{
    Super::BeginPlay();
}

void AManwFighterCharacter::MoveForward(float Value)
{
    if (!Controller || FMath::IsNearlyZero(Value)) return;
    const FRotator YawRotation(0.0f, Controller->GetControlRotation().Yaw, 0.0f);
    AddMovementInput(FRotationMatrix(YawRotation).GetUnitAxis(EAxis::X), Value);
}

void AManwFighterCharacter::MoveRight(float Value)
{
    if (!Controller || FMath::IsNearlyZero(Value)) return;
    const FRotator YawRotation(0.0f, Controller->GetControlRotation().Yaw, 0.0f);
    AddMovementInput(FRotationMatrix(YawRotation).GetUnitAxis(EAxis::Y), Value);
}

void AManwFighterCharacter::TurnCamera(float Value)
{
    AddControllerYawInput(Value);
}

void AManwFighterCharacter::LookCamera(float Value)
{
    AddControllerPitchInput(Value);
}

void AManwFighterCharacter::ToggleFlight()
{
    UCharacterMovementComponent* Movement = GetCharacterMovement();
    if (!Movement) return;

    bIsFlying = !bIsFlying;
    Movement->SetMovementMode(bIsFlying ? MOVE_Flying : MOVE_Falling);
    Movement->MaxFlySpeed = FlightSpeed;
    Movement->BrakingDecelerationFlying = 900.0f;
    Movement->GravityScale = 1.0f;
}

void AManwFighterCharacter::FireEnergyProjectile()
{
    if (!EnergyProjectileClass || !GetWorld()) return;

    const FVector SpawnLocation = GetActorLocation() + GetActorForwardVector() * 130.0f
        + FVector(0.0f, 0.0f, 55.0f);
    const FRotator SpawnRotation = Controller
        ? Controller->GetControlRotation()
        : GetActorRotation();

    FActorSpawnParameters SpawnParams;
    SpawnParams.Owner = this;
    SpawnParams.Instigator = this;

    AManwEnergyProjectile* Projectile = GetWorld()->SpawnActor<AManwEnergyProjectile>(
        EnergyProjectileClass, SpawnLocation, SpawnRotation, SpawnParams);

    if (Projectile)
    {
        Projectile->SetProjectileSpeed(ProjectileSpeed);
    }
}