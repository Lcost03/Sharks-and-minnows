using UnityEngine;
using UnityEngine.InputSystem;

public class AgentCamera : MonoBehaviour
{
    [Header("Following")]
    [SerializeField] private float cameraHeight = 0.5f;
    [SerializeField] private float followSpeed = 8f;
    [SerializeField] private float cameraDistance = 0.5f;

    [Header("Mouse Look")]
    [SerializeField] private float mouseSensitivity = 2f;
    [SerializeField] private float returnSpeed = 5f;
    [SerializeField] private float minPitch = -80f;
    [SerializeField] private float maxPitch = 80f;

    private Prey[] prey;
    private Predator[] predators;

    private int preyIndex = 0;
    private int predatorIndex = 0;

    private Transform currentTarget;

    private float yaw;
    private float pitch;

    private void Start()
    {
        RefreshAgents();

        if (prey.Length > 0)
        {
            currentTarget = prey[0].transform;
        }
        else if (predators.Length > 0)
        {
            currentTarget = predators[0].transform;
        }

        if (currentTarget != null)
        {
            yaw = currentTarget.eulerAngles.y;
            pitch = 0f;
        }
    }

    private void Update()
    {
        if (Keyboard.current == null)
            return;

        if (Keyboard.current.eKey.wasPressedThisFrame)
        {
            CyclePrey();
        }

        if (Keyboard.current.qKey.wasPressedThisFrame)
        {
            CyclePredator();
        }

        if (Mouse.current == null || currentTarget == null)
            return;

        if (Mouse.current.rightButton.isPressed)
        {
            LookAround();
        }
        else
        {
            ReturnToForwardView();
        }
    }

    private void LateUpdate()
    {
        if (currentTarget == null)
        {
            RefreshAgents();
            return;
        }

        // Follow the selected agent
        Vector3 targetPosition = currentTarget.position;

        targetPosition += Vector3.up * cameraHeight;
        targetPosition -= currentTarget.forward * cameraDistance;

        transform.position = Vector3.Lerp(
            transform.position,
            targetPosition,
            followSpeed * Time.deltaTime
        );

        // Apply camera rotation
        transform.rotation = Quaternion.Euler(pitch, yaw, 0f);
    }

    private void LookAround()
    {
        Vector2 mouseDelta = Mouse.current.delta.ReadValue();

        yaw += mouseDelta.x * mouseSensitivity;
        pitch -= mouseDelta.y * mouseSensitivity;

        pitch = Mathf.Clamp(pitch, minPitch, maxPitch);
    }

    private void ReturnToForwardView()
    {
        // Get the direction the agent is facing
        float targetYaw = currentTarget.eulerAngles.y;

        // Smoothly return camera yaw to agent's forward direction
        yaw = Mathf.LerpAngle(
            yaw,
            targetYaw,
            returnSpeed * Time.deltaTime
        );

        // Return camera vertically to center
        pitch = Mathf.Lerp(
            pitch,
            0f,
            returnSpeed * Time.deltaTime
        );
    }

    private void CyclePrey()
    {
        RefreshAgents();

        if (prey.Length == 0)
            return;

        preyIndex++;

        if (preyIndex >= prey.Length)
        {
            preyIndex = 0;
        }

        currentTarget = prey[preyIndex].transform;

        // Immediately face the new agent's forward direction
        yaw = currentTarget.eulerAngles.y;
        pitch = 0f;
    }

    private void CyclePredator()
    {
        RefreshAgents();

        if (predators.Length == 0)
            return;

        predatorIndex++;

        if (predatorIndex >= predators.Length)
        {
            predatorIndex = 0;
        }

        currentTarget = predators[predatorIndex].transform;

        // Immediately face the new agent's forward direction
        yaw = currentTarget.eulerAngles.y;
        pitch = 0f;
    }

    private void RefreshAgents()
    {
        prey = FindObjectsByType<Prey>(FindObjectsSortMode.None);
        predators = FindObjectsByType<Predator>(FindObjectsSortMode.None);

        if (prey.Length > 0)
            preyIndex = Mathf.Clamp(preyIndex, 0, prey.Length - 1);
        else
            preyIndex = 0;

        if (predators.Length > 0)
            predatorIndex = Mathf.Clamp(predatorIndex, 0, predators.Length - 1);
        else
            predatorIndex = 0;
    }
}