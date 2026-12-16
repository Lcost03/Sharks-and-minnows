using UnityEngine;
using UnityEngine.UI;

public class StaminaUI : MonoBehaviour
{
    [SerializeField] private PlayerMinnow player;
    [SerializeField] private Slider staminaSlider;

    private void Start()
    {
        staminaSlider.maxValue = player.MaxStamina;
        staminaSlider.value = player.Stamina;
    }

    private void Update()
    {
        staminaSlider.value = player.Stamina;
    }
}