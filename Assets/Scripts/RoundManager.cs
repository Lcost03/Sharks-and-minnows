using System.Collections.Generic;
using UnityEngine;

public class RoundManager : MonoBehaviour
{
    public static RoundManager Instance { get; private set; }

    [SerializeField] private MinnowsSpawner minnowsSpawner;
    [SerializeField] private SharkSpawner sharkSpawner;
    [SerializeField] private PlayerMinnow player;

    [Header("Round Scaling")]
    [SerializeField] private int predatorsAddedPerEaten = 1;

    private int currentPredatorCount;
    private int eatenThisRound;
    private int aliveThisRound;

    private bool playerSurvivedThisRound;

    private List<Prey> survivors = new List<Prey>();

    private void Awake()
    {
        if (Instance != null && Instance != this)
        {
            Destroy(gameObject);
            return;
        }

        Instance = this;
    }

    private void Start()
    {
        currentPredatorCount = sharkSpawner.sharkCount;

        // AI minnows + the player
        aliveThisRound = minnowsSpawner.preyCount + 1;

        minnowsSpawner.SpawnInitialPrey();
        sharkSpawner.SpawnInitialSharks();

        // Spawn player in the same random area as the AI minnows
        player.ResetForNewRound(
            minnowsSpawner.GetSafeSpawnPosition()
        );
    }

    public void ReportPreyEaten()
    {
        Debug.Log($"PREY EATEN | Before: {aliveThisRound}");

        eatenThisRound++;
        aliveThisRound--;

        Debug.Log($"PREY EATEN | After: {aliveThisRound}");

        CheckForEndRound();
    }

    public void ReportPreySurvived(Prey prey)
    {
        Debug.Log($"PREY SURVIVED | Before: {aliveThisRound}");

        survivors.Add(prey);

        prey.gameObject.SetActive(false);

        aliveThisRound--;

        Debug.Log($"PREY SURVIVED | After: {aliveThisRound}");

        CheckForEndRound();
    }

    public void ReportPlayerSurvived(PlayerMinnow playerMinnow)
    {
        Debug.Log($"PLAYER SURVIVED | Before: {aliveThisRound}");

        playerSurvivedThisRound = true;

        playerMinnow.gameObject.SetActive(false);

        aliveThisRound--;

        Debug.Log($"PLAYER SURVIVED | After: {aliveThisRound}");

        CheckForEndRound();
    }

    public void ReportPlayerEaten(PlayerMinnow playerMinnow)
    {
        Debug.Log($"PLAYER EATEN | Before: {aliveThisRound}");

        playerSurvivedThisRound = false;

        eatenThisRound++;
        aliveThisRound--;

        playerMinnow.gameObject.SetActive(false);

        Debug.Log($"PLAYER EATEN | After: {aliveThisRound}");

        CheckForEndRound();
    }

    private void CheckForEndRound()
    {
        if (aliveThisRound <= 0)
        {
            EndRound();
        }
    }

    private void EndRound()
    {
        // Increase shark count based on how many minnows were eaten
        currentPredatorCount +=
            eatenThisRound * predatorsAddedPerEaten;

        eatenThisRound = 0;

        // Store this round's survivors
        List<Prey> nextRoundPrey = survivors;

        // Reset list for next round
        survivors = new List<Prey>();

        // Respawn all surviving AI minnows
        foreach (Prey prey in nextRoundPrey)
        {
            minnowsSpawner.RespawnSurvivor(prey);
        }

        // Start count with AI survivors
        aliveThisRound = nextRoundPrey.Count;

        // Only bring player into the next round if they survived
        if (playerSurvivedThisRound)
        {
            player.ResetForNewRound(
                minnowsSpawner.GetSafeSpawnPosition()
            );

            aliveThisRound++;
        }

        playerSurvivedThisRound = false;

        // Respawn sharks with updated amount
        sharkSpawner.RespawnSharks(currentPredatorCount);

        Debug.Log(
            $"NEW ROUND | Minnows: {aliveThisRound} | Sharks: {currentPredatorCount}"
        );
    }
}