using UnityEngine;
using UnityEngine.InputSystem;

[RequireComponent(typeof(CharacterController))]
public class PlayerMinnow : MonoBehaviour
{
    [Header("References")]
    [SerializeField] private Transform playerCamera;

    [Header("Movement")]
    [SerializeField] private float walkSpeed = 8f;
    [SerializeField] private float sprintSpeed = 13f;

    [Header("Mouse Look")]
    [SerializeField] private float mouseSensitivity = 0.1f;
    [SerializeField] private float maxLookAngle = 80f;

    [Header("Stamina")]
    [SerializeField] private float maxStamina = 5f;
    [SerializeField] private float staminaDrainRate = 1f;
    [SerializeField] private float staminaRegenRate = 1.5f;
    [SerializeField] private float staminaRegenDelay = 0.75f;

    private CharacterController controller;

    private bool hasSurvived;

    private float stamina;
    private float cameraPitch;
    private float regenTimer;

    private bool isSprinting;

    public float Stamina => stamina;
    public float MaxStamina => maxStamina;

    private void Awake()
    {
        controller = GetComponent<CharacterController>();

        if (controller == null)
        {
            Debug.LogError("PlayerMinnow needs a CharacterController!");
        }
    }

    private void Start()
    {
        stamina = maxStamina;

        Cursor.lockState = CursorLockMode.Locked;
        Cursor.visible = false;
    }

    private void Update()
    {
        HandleLook();
        HandleMovement();
        UpdateStamina();
    }

    private void HandleLook()
    {
        Vector2 mouseDelta = Mouse.current.delta.ReadValue();

        float mouseX =
            mouseDelta.x * mouseSensitivity;

        float mouseY =
            mouseDelta.y * mouseSensitivity;

        // Rotate player left/right
        transform.Rotate(Vector3.up * mouseX);

        // Rotate camera up/down
        cameraPitch -= mouseY;

        cameraPitch = Mathf.Clamp(
            cameraPitch,
            -maxLookAngle,
            maxLookAngle
        );

        playerCamera.localRotation = Quaternion.Euler(
            cameraPitch,
            0f,
            0f
        );
    }

    private void HandleMovement()
    {
        Vector2 input = Vector2.zero;

        if (Keyboard.current.wKey.isPressed)
            input.y += 1f;

        if (Keyboard.current.sKey.isPressed)
            input.y -= 1f;

        if (Keyboard.current.dKey.isPressed)
            input.x += 1f;

        if (Keyboard.current.aKey.isPressed)
            input.x -= 1f;

        Vector3 movement =
            transform.right * input.x +
            transform.forward * input.y;

        // Prevent diagonal movement from being faster
        movement = Vector3.ClampMagnitude(
            movement,
            1f
        );

        bool sprintHeld =
            Keyboard.current.leftShiftKey.isPressed;

        isSprinting =
            sprintHeld &&
            movement.sqrMagnitude > 0.01f &&
            stamina > 0f;

        float currentSpeed =
            isSprinting
                ? sprintSpeed
                : walkSpeed;

        controller.Move(
            movement *
            currentSpeed *
            Time.deltaTime
        );
    }

    private void UpdateStamina()
    {
        if (isSprinting)
        {
            stamina -=
                staminaDrainRate *
                Time.deltaTime;

            stamina = Mathf.Max(
                stamina,
                0f
            );

            regenTimer =
                staminaRegenDelay;

            if (stamina <= 0f)
            {
                isSprinting = false;
            }
        }
        else
        {
            if (regenTimer > 0f)
            {
                regenTimer -= Time.deltaTime;
            }
            else
            {
                stamina +=
                    staminaRegenRate *
                    Time.deltaTime;

                stamina = Mathf.Min(
                    stamina,
                    maxStamina
                );
            }
        }
    }

    private void OnTriggerEnter(Collider other)
    {
        if (
            other.CompareTag("SafeZone") &&
            !hasSurvived
        )
        {
            hasSurvived = true;

            RoundManager.Instance
                .ReportPlayerSurvived(this);

            return;
        }

        if (
            other.GetComponent<Predator>() != null
        )
        {
            RoundManager.Instance
                .ReportPlayerEaten(this);
        }
    }

    public void ResetForNewRound(
        Vector3 spawnPosition
    )
    {
        // Reactivate player if they were disabled
        gameObject.SetActive(true);

        // Safety check in case Awake hasn't assigned it yet
        if (controller == null)
        {
            controller = GetComponent<CharacterController>();
        }

        hasSurvived = false;

        stamina = maxStamina;
        regenTimer = 0f;
        isSprinting = false;

        cameraPitch = 0f;

        // CharacterController can interfere with
        // directly changing transform.position
        controller.enabled = false;

        transform.position = spawnPosition;

        controller.enabled = true;

        // Reset camera pitch
        playerCamera.localRotation =
            Quaternion.identity;
    }
}