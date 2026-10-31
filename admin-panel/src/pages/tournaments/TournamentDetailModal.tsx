import React, { useEffect, useState } from 'react';
import { tournamentsService } from '../../services/tournaments.service';
import { Tournament } from '../../types/tournament';
import { Modal } from '../../components/common/Modal';
import { Badge } from '../../components/common/Badge';
import { Users, Calendar, Trophy, Swords, MapPin, CheckCircle, XCircle, Clock, Plus, Zap, Shield, Phone, ChevronDown, ChevronUp, Trash2 } from 'lucide-react';

interface TournamentDetailModalProps {
  tournament: Tournament | null;
  isOpen: boolean;
  onClose: () => void;
  onRefresh?: () => void;
}

export const TournamentDetailModal: React.FC<TournamentDetailModalProps> = ({
  tournament,
  isOpen,
  onClose,
  onRefresh,
}) => {
  const [activeTab, setActiveTab] = useState<'registrations' | 'fixtures' | 'standings'>('registrations');
  const [registrations, setRegistrations] = useState<any[]>([]);
  const [fixtures, setFixtures] = useState<any[]>([]);
  const [standings, setStandings] = useState<any[]>([]);
  const [loading, setLoading] = useState(false);
  const [statusUpdating, setStatusUpdating] = useState(false);
  const [expandedTeamId, setExpandedTeamId] = useState<string | null>(null);

  // Custom Fixture Modal Form State
  const [showAddFixture, setShowAddFixture] = useState(false);
  const [teamAId, setTeamAId] = useState('');
  const [teamBId, setTeamBId] = useState('');
  const [teamAName, setTeamAName] = useState('');
  const [teamBName, setTeamBName] = useState('');
  const [venue, setVenue] = useState('');
  const [roundOrGroup, setRoundOrGroup] = useState('Group Stage - Match 1');
  const [scheduledAt, setScheduledAt] = useState('');
  const [submittingFixture, setSubmittingFixture] = useState(false);

  // Standing Adjustment Form State
  const [showAdjustmentForm, setShowAdjustmentForm] = useState(false);
  const [adjTeamId, setAdjTeamId] = useState('');
  const [adjPoints, setAdjPoints] = useState(0);
  const [adjReason, setAdjReason] = useState('');
  const [submittingAdj, setSubmittingAdj] = useState(false);
  const [adjustments, setAdjustments] = useState<any[]>([]);

  const loadData = async () => {
    if (!tournament) return;
    setLoading(true);
    try {
      if (registrations.length === 0 || activeTab === 'registrations') {
        const regRes = await tournamentsService.getTournamentRegistrations(tournament.id);
        setRegistrations(Array.isArray(regRes) ? regRes : regRes?.data || []);
      }
      if (activeTab === 'fixtures') {
        const res = await tournamentsService.getTournamentFixtures(tournament.id);
        setFixtures(Array.isArray(res) ? res : res?.data || []);
      } else if (activeTab === 'standings') {
        const res = await tournamentsService.getTournamentStandings(tournament.id);
        setStandings(Array.isArray(res) ? res : res?.data || []);
        try {
          const adjRes = await tournamentsService.getStandingAdjustments(tournament.id);
          setAdjustments(Array.isArray(adjRes) ? adjRes : adjRes?.data || []);
        } catch (_) {}
      }
    } catch (err) {
      console.error('Failed to load tournament detail tab:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    if (isOpen && tournament) {
      loadData();
    }
  }, [isOpen, tournament, activeTab]);

  if (!tournament) return null;

  const availableTeams = registrations
    .map((r) => ({
      id: r.teamId || r.team?.id,
      name: r.team?.name || r.teamName || 'Registered Team',
      status: r.status,
    }))
    .filter((t) => Boolean(t.id));

  const approvedTeams = availableTeams.filter((t) => t.status === 'APPROVED');
  const teamsForDropdown = approvedTeams.length > 0 ? approvedTeams : availableTeams;

  const handleUpdateRegStatus = async (regId: string, newStatus: 'APPROVED' | 'REJECTED') => {
    try {
      await tournamentsService.updateRegistrationStatus(tournament.id, regId, newStatus);
      loadData();
      if (onRefresh) onRefresh();
    } catch (err) {
      alert('Failed to update registration status: ' + err);
    }
  };

  const handleStatusChange = async (newStatus: string) => {
    setStatusUpdating(true);
    try {
      await tournamentsService.updateTournamentStatus(tournament.id, newStatus);
      if (onRefresh) onRefresh();
      loadData();
    } catch (err) {
      alert('Failed to update tournament status: ' + err);
    } finally {
      setStatusUpdating(false);
    }
  };

  const handleAutoGenerateFixtures = async () => {
    try {
      await tournamentsService.generateFixtures(tournament.id);
      alert('Match fixtures auto-generated successfully!');
      setActiveTab('fixtures');
      loadData();
    } catch (err) {
      alert('Failed to generate fixtures: ' + err);
    }
  };

  const handleDeleteFixture = async (matchId: string) => {
    if (!tournament) return;
    if (!confirm('Are you sure you want to delete this match fixture? This action cannot be undone.')) {
      return;
    }
    try {
      await tournamentsService.deleteFixture(tournament.id, matchId);
      alert('Match fixture deleted successfully!');
      loadData();
      if (onRefresh) onRefresh();
    } catch (err: any) {
      alert('Failed to delete fixture: ' + (err.response?.data?.message || err.message || err));
    }
  };

  const handleCreateCustomFixture = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!teamAId || !teamBId) {
      alert('Please select both Team A and Team B from registered teams.');
      return;
    }
    if (teamAId === teamBId) {
      alert('Team A and Team B cannot be the same team.');
      return;
    }
    setSubmittingFixture(true);
    try {
      await tournamentsService.createCustomFixture(tournament.id, {
        teamAId,
        teamBId,
        teamAName: teamAName || undefined,
        teamBName: teamBName || undefined,
        venue: venue.trim() || tournament.location || undefined,
        roundOrGroup: roundOrGroup.trim() || undefined,
        scheduledAt: scheduledAt ? new Date(scheduledAt).toISOString() : new Date().toISOString(),
      });
      alert('Custom match fixture created successfully!');
      setShowAddFixture(false);
      setTeamAId('');
      setTeamBId('');
      setTeamAName('');
      setTeamBName('');
      setActiveTab('fixtures');
      loadData();
    } catch (err: any) {
      alert('Failed to create fixture: ' + (err.response?.data?.message || err.message || err));
    } finally {
      setSubmittingFixture(false);
    }
  };

  const handleCreateStandingAdjustment = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!adjTeamId) {
      alert('Please select a team.');
      return;
    }
    setSubmittingAdj(true);
    try {
      await tournamentsService.addStandingAdjustment(tournament.id, {
        teamId: adjTeamId,
        pointsAdjustment: Number(adjPoints),
        reason: adjReason.trim() || 'Manual Admin Points Adjustment',
      });
      alert('Standing adjustment applied successfully!');
      setShowAdjustmentForm(false);
      setAdjTeamId('');
      setAdjPoints(0);
      setAdjReason('');
      loadData();
    } catch (err: any) {
      alert('Failed to apply standing adjustment: ' + (err.response?.data?.message || err.message || err));
    } finally {
      setSubmittingAdj(false);
    }
  };

  const handleDeleteTournament = async () => {
    if (!tournament) return;
    if (!confirm(`Are you sure you want to permanently delete tournament "${tournament.name}"? This action cannot be undone.`)) {
      return;
    }
    try {
      await tournamentsService.deleteTournament(tournament.id);
      alert('Tournament deleted successfully!');
      onClose();
      if (onRefresh) onRefresh();
    } catch (err: any) {
      alert('Failed to delete tournament: ' + (err.response?.data?.message || err.message || err));
    }
  };

  return (
    <Modal isOpen={isOpen} onClose={onClose} title={`Tournament: ${tournament.name}`} maxWidth="xl">
      <div className="space-y-4">
        {/* Top Header Card */}
        <div className="bg-slate-950/80 p-4 rounded-xl border border-slate-800 space-y-3">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <h3 className="text-lg font-bold text-slate-100">{tournament.name}</h3>
              <p className="text-xs text-slate-400 mt-0.5 flex items-center gap-2">
                <span>{tournament.sport?.name || 'General Sport'}</span> • <span>{tournament.format}</span> • <span>{tournament.location || tournament.city || 'Venue TBD'}</span>
              </p>
            </div>

            <div className="flex items-center gap-2">
              <span className="text-xs text-slate-400">Status:</span>
              <select
                value={tournament.status}
                disabled={statusUpdating}
                onChange={(e) => handleStatusChange(e.target.value)}
                className="bg-slate-900 border border-slate-700 text-xs font-semibold rounded-lg px-2.5 py-1.5 text-slate-200 focus:outline-none focus:border-indigo-500"
              >
                <option value="REGISTRATION_OPEN">REGISTRATION_OPEN</option>
                <option value="REGISTRATION_CLOSED">REGISTRATION_CLOSED</option>
                <option value="FIXTURES_GENERATED">FIXTURES_GENERATED</option>
                <option value="ONGOING">ONGOING</option>
                <option value="COMPLETED">COMPLETED</option>
                <option value="CANCELLED">CANCELLED</option>
              </select>

              <button
                onClick={handleDeleteTournament}
                className="px-2.5 py-1.5 bg-rose-500/15 hover:bg-rose-500/30 text-rose-400 hover:text-rose-300 border border-rose-500/40 rounded-lg text-xs font-semibold flex items-center gap-1.5 transition-colors"
                title="Delete this tournament"
              >
                <Trash2 className="w-3.5 h-3.5" />
                <span>Delete Tournament</span>
              </button>
            </div>
          </div>
        </div>

        {/* Navigation Tabs */}
        <div className="flex border-b border-slate-800 text-xs font-semibold text-slate-400">
          <button
            onClick={() => setActiveTab('registrations')}
            className={`flex items-center gap-2 py-2.5 px-4 border-b-2 transition-colors ${
              activeTab === 'registrations'
                ? 'border-indigo-500 text-indigo-400'
                : 'border-transparent hover:text-slate-200'
            }`}
          >
            <Users className="w-4 h-4" />
            <span>Team & Player Registrations ({registrations.length})</span>
          </button>
          <button
            onClick={() => setActiveTab('fixtures')}
            className={`flex items-center gap-2 py-2.5 px-4 border-b-2 transition-colors ${
              activeTab === 'fixtures'
                ? 'border-indigo-500 text-indigo-400'
                : 'border-transparent hover:text-slate-200'
            }`}
          >
            <Swords className="w-4 h-4" />
            <span>Match Fixtures ({fixtures.length})</span>
          </button>
          <button
            onClick={() => setActiveTab('standings')}
            className={`flex items-center gap-2 py-2.5 px-4 border-b-2 transition-colors ${
              activeTab === 'standings'
                ? 'border-indigo-500 text-indigo-400'
                : 'border-transparent hover:text-slate-200'
            }`}
          >
            <Trophy className="w-4 h-4" />
            <span>Scores & Standings</span>
          </button>
        </div>

        {/* Tab 1: Team & Player Registrations */}
        {activeTab === 'registrations' && (
          <div className="space-y-3 max-h-[60vh] overflow-y-auto pr-1">
            {loading ? (
              <div className="p-8 text-center text-xs text-slate-400">Loading team registrations...</div>
            ) : registrations.length === 0 ? (
              <div className="p-8 text-center text-xs text-slate-400 border border-dashed border-slate-800 rounded-xl">
                <Users className="w-8 h-8 text-slate-600 mx-auto mb-2" />
                <p className="font-semibold text-slate-300">No teams registered yet</p>
                <p className="text-slate-500 mt-1">When team captains register for this tournament, their rosters and details will appear here.</p>
              </div>
            ) : (
              registrations.map((reg) => {
                const team = reg.team || {};
                const teamName = team.name || reg.teamName || 'Registered Squad';
                const captName = reg.captainName || team.captainName || 'Team Captain';
                const captMobile = reg.captainMobile || team.captainMobile || team.mobileNumber || 'N/A';
                const isApproved = reg.status === 'APPROVED';
                const isExpanded = expandedTeamId === reg.id;

                let rosterPlayers: any[] = [];
                if (Array.isArray(reg.rosterDetails)) {
                  rosterPlayers = reg.rosterDetails;
                } else if (Array.isArray(team.rosterDetails)) {
                  rosterPlayers = team.rosterDetails;
                }

                return (
                  <div key={reg.id} className="bg-slate-950/60 border border-slate-800 rounded-xl overflow-hidden">
                    <div className="p-3.5 flex flex-wrap items-center justify-between gap-3">
                      <div className="flex items-center gap-3">
                        <div className="w-10 h-10 rounded-lg bg-indigo-950/80 border border-indigo-800/60 flex items-center justify-center shrink-0">
                          <Shield className="w-5 h-5 text-indigo-400" />
                        </div>
                        <div>
                          <div className="flex items-center gap-2">
                            <span className="font-bold text-slate-100 text-sm">{teamName}</span>
                            <Badge variant={isApproved ? 'success' : reg.status === 'REJECTED' ? 'danger' : 'warning'}>
                              {reg.status || 'PENDING'}
                            </Badge>
                          </div>
                          <p className="text-xs text-slate-400 mt-0.5 flex items-center gap-3">
                            <span>Captain: <strong className="text-slate-300">{captName}</strong></span>
                            <span className="flex items-center gap-1"><Phone className="w-3 h-3 text-slate-500" /> {captMobile}</span>
                            <span>Roster: {rosterPlayers.length} Players</span>
                          </p>
                        </div>
                      </div>

                      <div className="flex items-center gap-2">
                        {rosterPlayers.length > 0 && (
                          <button
                            onClick={() => setExpandedTeamId(isExpanded ? null : reg.id)}
                            className="px-2.5 py-1 text-xs bg-slate-900 border border-slate-800 hover:bg-slate-800 text-slate-300 rounded-lg flex items-center gap-1 transition-colors"
                          >
                            <span>{isExpanded ? 'Hide Roster' : 'View Roster'}</span>
                            {isExpanded ? <ChevronUp className="w-3.5 h-3.5" /> : <ChevronDown className="w-3.5 h-3.5" />}
                          </button>
                        )}

                        {!isApproved && (
                          <button
                            onClick={() => handleUpdateRegStatus(reg.id, 'APPROVED')}
                            className="px-3 py-1 text-xs bg-emerald-600 hover:bg-emerald-500 text-white font-semibold rounded-lg flex items-center gap-1 transition-colors"
                          >
                            <CheckCircle className="w-3.5 h-3.5" />
                            <span>Approve</span>
                          </button>
                        )}
                        {reg.status !== 'REJECTED' && (
                          <button
                            onClick={() => handleUpdateRegStatus(reg.id, 'REJECTED')}
                            className="px-3 py-1 text-xs bg-red-950/80 border border-red-800/80 hover:bg-red-900 text-red-300 rounded-lg flex items-center gap-1 transition-colors"
                          >
                            <XCircle className="w-3.5 h-3.5" />
                            <span>Reject</span>
                          </button>
                        )}
                      </div>
                    </div>

                    {/* Roster Breakdown Accordion */}
                    {isExpanded && rosterPlayers.length > 0 && (
                      <div className="bg-slate-900/90 border-t border-slate-800/80 p-3 space-y-2">
                        <p className="text-[11px] font-bold uppercase tracking-wider text-indigo-400">Verified Roster & Player IDs</p>
                        <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
                          {rosterPlayers.map((p: any, idx: number) => (
                            <div key={idx} className="bg-slate-950/80 p-2 rounded-lg border border-slate-800 flex items-center justify-between text-xs">
                              <div>
                                <p className="font-semibold text-slate-200">{p.name || 'Player'}</p>
                                <p className="text-[11px] text-slate-400">{p.role || 'Member'} • {p.playerCode || 'PX-IND-SQUAD'}</p>
                              </div>
                              {p.contactNo && (
                                <span className="text-[11px] text-slate-500 flex items-center gap-1">
                                  <Phone className="w-3 h-3" /> {p.contactNo}
                                </span>
                              )}
                            </div>
                          ))}
                        </div>
                      </div>
                    )}
                  </div>
                );
              })
            )}
          </div>
        )}

        {/* Tab 2: Match Fixtures & Brackets */}
        {activeTab === 'fixtures' && (
          <div className="space-y-3 max-h-[60vh] overflow-y-auto pr-1">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs text-slate-400 font-medium">Tournament Match Fixtures</span>
              <div className="flex items-center gap-2">
                <button
                  onClick={handleAutoGenerateFixtures}
                  className="px-3 py-1.5 text-xs bg-emerald-600 hover:bg-emerald-500 text-white font-semibold rounded-lg flex items-center gap-1 transition-colors"
                >
                  <Zap className="w-3.5 h-3.5" />
                  <span>Auto-Generate Draws</span>
                </button>
                <button
                  onClick={() => setShowAddFixture(!showAddFixture)}
                  className="px-3 py-1.5 text-xs bg-indigo-600 hover:bg-indigo-500 text-white font-semibold rounded-lg flex items-center gap-1 transition-colors"
                >
                  <Plus className="w-3.5 h-3.5" />
                  <span>Add Custom Match</span>
                </button>
              </div>
            </div>

            {/* Custom Match Form */}
            {showAddFixture && (
              <form onSubmit={handleCreateCustomFixture} className="bg-slate-950 p-4 rounded-xl border border-indigo-900/60 space-y-3">
                <h4 className="text-xs font-bold text-indigo-400 uppercase tracking-wider">Schedule Custom Match Fixture</h4>
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  <div>
                    <label className="text-[11px] text-slate-400">Team A (Home)</label>
                    <select
                      required
                      value={teamAId}
                      onChange={(e) => {
                        const id = e.target.value;
                        setTeamAId(id);
                        const match = teamsForDropdown.find((t) => t.id === id);
                        if (match) setTeamAName(match.name);
                      }}
                      className="w-full mt-1 bg-slate-900 border border-slate-800 rounded-lg p-2 text-xs text-slate-200"
                    >
                      <option value="">Select Home Team</option>
                      {teamsForDropdown.map((t) => (
                        <option key={t.id} value={t.id}>
                          {t.name} ({t.status || 'APPROVED'})
                        </option>
                      ))}
                    </select>
                  </div>
                  <div>
                    <label className="text-[11px] text-slate-400">Team B (Away)</label>
                    <select
                      required
                      value={teamBId}
                      onChange={(e) => {
                        const id = e.target.value;
                        setTeamBId(id);
                        const match = teamsForDropdown.find((t) => t.id === id);
                        if (match) setTeamBName(match.name);
                      }}
                      className="w-full mt-1 bg-slate-900 border border-slate-800 rounded-lg p-2 text-xs text-slate-200"
                    >
                      <option value="">Select Away Team</option>
                      {teamsForDropdown.map((t) => (
                        <option key={t.id} value={t.id}>
                          {t.name} ({t.status || 'APPROVED'})
                        </option>
                      ))}
                    </select>
                  </div>
                  <div>
                    <label className="text-[11px] text-slate-400">Round / Group</label>
                    <input
                      type="text"
                      placeholder="Group Stage - Match 1"
                      value={roundOrGroup}
                      onChange={(e) => setRoundOrGroup(e.target.value)}
                      className="w-full mt-1 bg-slate-900 border border-slate-800 rounded-lg p-2 text-xs text-slate-200"
                    />
                  </div>
                  <div>
                    <label className="text-[11px] text-slate-400">Match Date & Time</label>
                    <input
                      type="datetime-local"
                      value={scheduledAt}
                      onChange={(e) => setScheduledAt(e.target.value)}
                      className="w-full mt-1 bg-slate-900 border border-slate-800 rounded-lg p-2 text-xs text-slate-200"
                    />
                  </div>
                </div>
                <div className="flex justify-end gap-2 pt-1">
                  <button
                    type="button"
                    onClick={() => setShowAddFixture(false)}
                    className="px-3 py-1.5 text-xs text-slate-400 hover:text-slate-200"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    disabled={submittingFixture}
                    className="px-4 py-1.5 text-xs bg-indigo-600 hover:bg-indigo-500 text-white font-semibold rounded-lg"
                  >
                    {submittingFixture ? 'Saving...' : 'Create Fixture'}
                  </button>
                </div>
              </form>
            )}

            {loading ? (
              <div className="p-8 text-center text-xs text-slate-400">Loading match fixtures...</div>
            ) : fixtures.length === 0 ? (
              <div className="p-8 text-center text-xs text-slate-400 border border-dashed border-slate-800 rounded-xl">
                <Swords className="w-8 h-8 text-slate-600 mx-auto mb-2" />
                <p className="font-semibold text-slate-300">No match fixtures scheduled</p>
                <p className="text-slate-500 mt-1">Click "Auto-Generate Draws" or "Add Custom Match" to set up match schedules.</p>
              </div>
            ) : (
              fixtures.map((m) => {
                const getTeamName = (index: 0 | 1, fallback: string) => {
                  const mt = m.matchTeams?.[index];
                  if (mt?.team?.name) return mt.team.name;
                  if (mt?.name) return mt.name;

                  const teamId = mt?.teamId || (index === 0 ? m.teamAId : m.teamBId);
                  if (teamId) {
                    const reg = registrations.find(
                      (r) => (r.teamId || r.team?.id) === teamId
                    );
                    if (reg?.team?.name) return reg.team.name;
                    if (reg?.teamName) return reg.teamName;
                  }

                  if (index === 0 && (m.teamAName || m.homeTeam?.name)) {
                    return m.teamAName || m.homeTeam?.name;
                  }
                  if (index === 1 && (m.teamBName || m.awayTeam?.name)) {
                    return m.teamBName || m.awayTeam?.name;
                  }
                  if (m.teams?.[index]?.team?.name) return m.teams[index].team.name;
                  if (m.teams?.[index]?.name) return m.teams[index].name;

                  if (m.title && typeof m.title === 'string' && m.title.includes(' vs ')) {
                    const parts = m.title.split(' vs ');
                    if (parts.length === 2) {
                      if (index === 0) {
                        const left = parts[0];
                        const colonIdx = left.lastIndexOf(': ');
                        return (colonIdx !== -1 ? left.substring(colonIdx + 2) : left).trim();
                      } else {
                        return parts[1].trim();
                      }
                    }
                  }

                  return fallback;
                };

                const teamA = getTeamName(0, 'Team A');
                const teamB = getTeamName(1, 'Team B');
                const scoreA = m.matchTeams?.[0]?.score ?? m.homeScore ?? m.teams?.[0]?.score ?? '-';
                const scoreB = m.matchTeams?.[1]?.score ?? m.awayScore ?? m.teams?.[1]?.score ?? '-';
                const roundText = m.roundOrGroup || (m.roundNumber ? `Round ${m.roundNumber}` : (m.description || 'Fixture Match'));
                const isLive = m.status === 'LIVE';

                return (
                  <div key={m.id} className="bg-slate-950/60 p-3.5 rounded-xl border border-slate-800 flex items-center justify-between gap-3 text-xs">
                    <div className="space-y-1">
                      <div className="flex items-center gap-2">
                        <span className="font-semibold text-indigo-400">{roundText}</span>
                        <Badge variant={isLive ? 'danger' : m.status === 'COMPLETED' ? 'success' : 'neutral'}>
                          {m.status || 'UPCOMING'}
                        </Badge>
                      </div>
                      <p className="font-bold text-slate-100 text-sm">
                        {teamA} <span className="text-slate-500 font-normal">vs</span> {teamB}
                      </p>
                      <p className="text-[11px] text-slate-400 flex items-center gap-3">
                        <span className="flex items-center gap-1"><Calendar className="w-3 h-3 text-slate-500" /> {new Date(m.scheduledAt || Date.now()).toLocaleDateString()}</span>
                        <span className="flex items-center gap-1"><MapPin className="w-3 h-3 text-slate-500" /> {m.venue || tournament.location || 'TBD'}</span>
                      </p>
                    </div>

                    <div className="flex items-center gap-2">
                      <div className="text-right shrink-0 bg-slate-900 border border-slate-800 px-3 py-1.5 rounded-lg">
                        <p className="text-[10px] text-slate-500 font-semibold uppercase">Score</p>
                        <p className="font-extrabold text-slate-100 text-sm">{scoreA} - {scoreB}</p>
                      </div>

                      <button
                        type="button"
                        onClick={() => handleDeleteFixture(m.id)}
                        className="p-2 text-slate-500 hover:text-red-400 hover:bg-red-950/50 rounded-lg transition-colors border border-transparent hover:border-red-900/50"
                        title="Delete Match Fixture"
                      >
                        <Trash2 className="w-4 h-4" />
                      </button>
                    </div>
                  </div>
                );
              })
            )}
          </div>
        )}

        {/* Tab 3: Match Scores & Standings */}
        {activeTab === 'standings' && (
          <div className="space-y-3 max-h-[60vh] overflow-y-auto pr-1">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs text-slate-400 font-medium">Points Table & Manual Adjustments</span>
              <button
                onClick={() => setShowAdjustmentForm(!showAdjustmentForm)}
                className="px-3 py-1.5 text-xs bg-amber-600 hover:bg-amber-500 text-white font-semibold rounded-lg flex items-center gap-1 transition-colors"
              >
                <Plus className="w-3.5 h-3.5" />
                <span>Adjust Points / Penalty</span>
              </button>
            </div>

            {/* Standing Adjustment Form */}
            {showAdjustmentForm && (
              <form onSubmit={handleCreateStandingAdjustment} className="bg-slate-950 p-4 rounded-xl border border-amber-900/60 space-y-3">
                <h4 className="text-xs font-bold text-amber-400 uppercase tracking-wider">Apply Manual Standing Adjustment</h4>
                <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
                  <div>
                    <label className="text-[11px] text-slate-400">Select Team</label>
                    <select
                      required
                      value={adjTeamId}
                      onChange={(e) => setAdjTeamId(e.target.value)}
                      className="w-full mt-1 bg-slate-900 border border-slate-800 rounded-lg p-2 text-xs text-slate-200"
                    >
                      <option value="">Select Team</option>
                      {standings.map((st) => (
                        <option key={st.teamId || st.team?.id || st.id} value={st.teamId || st.team?.id || st.id}>
                          {st.teamName || st.team?.name || 'Squad'}
                        </option>
                      ))}
                    </select>
                  </div>
                  <div>
                    <label className="text-[11px] text-slate-400">Points (+/- Adjustment)</label>
                    <input
                      type="number"
                      required
                      placeholder="e.g. -2 for penalty, +1 for bonus"
                      value={adjPoints}
                      onChange={(e) => setAdjPoints(Number(e.target.value))}
                      className="w-full mt-1 bg-slate-900 border border-slate-800 rounded-lg p-2 text-xs text-slate-200"
                    />
                  </div>
                  <div>
                    <label className="text-[11px] text-slate-400">Reason / Notes</label>
                    <input
                      type="text"
                      required
                      placeholder="e.g. Slow Over Rate penalty"
                      value={adjReason}
                      onChange={(e) => setAdjReason(e.target.value)}
                      className="w-full mt-1 bg-slate-900 border border-slate-800 rounded-lg p-2 text-xs text-slate-200"
                    />
                  </div>
                </div>
                <div className="flex justify-end gap-2 pt-1">
                  <button
                    type="button"
                    onClick={() => setShowAdjustmentForm(false)}
                    className="px-3 py-1.5 text-xs text-slate-400 hover:text-slate-200"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    disabled={submittingAdj}
                    className="px-4 py-1.5 text-xs bg-amber-600 hover:bg-amber-500 text-white font-semibold rounded-lg"
                  >
                    {submittingAdj ? 'Saving...' : 'Apply Adjustment'}
                  </button>
                </div>
              </form>
            )}

            {loading ? (
              <div className="p-8 text-center text-xs text-slate-400">Loading tournament standings...</div>
            ) : standings.length === 0 ? (
              <div className="p-8 text-center text-xs text-slate-400 border border-dashed border-slate-800 rounded-xl">
                <Trophy className="w-8 h-8 text-slate-600 mx-auto mb-2" />
                <p className="font-semibold text-slate-300">No standings calculated yet</p>
                <p className="text-slate-500 mt-1">Standings and points table will update automatically as matches complete.</p>
              </div>
            ) : (
              <div className="space-y-4">
                <div className="overflow-x-auto">
                  <table className="w-full text-left text-xs text-slate-300">
                    <thead className="bg-slate-950 text-slate-400 uppercase tracking-wider text-[10px]">
                      <tr>
                        <th className="py-2.5 px-3">#</th>
                        <th className="py-2.5 px-3">Team Name</th>
                        <th className="py-2.5 px-3">P</th>
                        <th className="py-2.5 px-3">W</th>
                        <th className="py-2.5 px-3">L</th>
                        <th className="py-2.5 px-3">D/T</th>
                        <th className="py-2.5 px-3 font-bold text-indigo-400">PTS</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-slate-800/60">
                      {standings.map((st, idx) => (
                        <tr key={st.id || idx} className="hover:bg-slate-800/40">
                          <td className="py-2.5 px-3 font-bold text-slate-400">{st.rank || idx + 1}</td>
                          <td className="py-2.5 px-3 font-semibold text-slate-100">{st.teamName || st.team?.name || 'Squad'}</td>
                          <td className="py-2.5 px-3 text-slate-300">{st.played || 0}</td>
                          <td className="py-2.5 px-3 text-emerald-400 font-semibold">{st.won || 0}</td>
                          <td className="py-2.5 px-3 text-red-400">{st.lost || 0}</td>
                          <td className="py-2.5 px-3 text-slate-400">{st.drawn || st.tied || 0}</td>
                          <td className="py-2.5 px-3 font-extrabold text-indigo-300">{st.points || 0}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>

                {/* Standing Adjustments Audit Log */}
                {adjustments.length > 0 && (
                  <div className="bg-slate-950/60 p-3 rounded-xl border border-slate-800 space-y-2">
                    <p className="text-[11px] font-bold uppercase tracking-wider text-amber-400">Applied Standing Adjustments ({adjustments.length})</p>
                    <div className="space-y-1.5">
                      {adjustments.map((adj) => (
                        <div key={adj.id} className="p-2 bg-slate-900 rounded-lg text-[11px] flex items-center justify-between text-slate-300 border border-slate-800">
                          <div>
                            <span className="font-semibold text-slate-200">{adj.team?.name || 'Team'}</span>
                            <span className="text-slate-400 ml-2">• Reason: {adj.reason || 'Admin adjustment'}</span>
                          </div>
                          <span className={`font-bold ${adj.pointsAdjustment >= 0 ? 'text-emerald-400' : 'text-red-400'}`}>
                            {adj.pointsAdjustment >= 0 ? `+${adj.pointsAdjustment}` : adj.pointsAdjustment} PTS
                          </span>
                        </div>
                      ))}
                    </div>
                  </div>
                )}
              </div>
            )}
          </div>
        )}
      </div>
    </Modal>
  );
};
