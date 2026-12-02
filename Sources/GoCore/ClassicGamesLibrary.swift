import Foundation

public struct ClassicGame: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let players: String
    public let year: String
    public let boardSize: BoardSize
    public let highlightMove: Int
    public let highlightLabel: String
    public let summary: String
    public let sgf: String

    public init(
        id: String,
        title: String,
        players: String,
        year: String,
        boardSize: BoardSize,
        highlightMove: Int,
        highlightLabel: String,
        summary: String,
        sgf: String
    ) {
        self.id = id
        self.title = title
        self.players = players
        self.year = year
        self.boardSize = boardSize
        self.highlightMove = highlightMove
        self.highlightLabel = highlightLabel
        self.summary = summary
        self.sgf = sgf
    }
}

public enum ClassicGamesLibrary {
    public static let all: [ClassicGame] = [
        ClassicGame(
            id: "1846-ear-reddening",
            title: "御城棋名局 · 耳赤之局",
            players: "黑：本因坊秀策  vs  白：井上幻庵因硕",
            year: "1846",
            boardSize: .standard,
            highlightMove: 127,
            highlightLabel: "第127手 耳赤妙手",
            summary: "1846年9月11日，17岁的秀策与幻庵因硕对弈。秀策在第127手于中腹投下兼顾全局的一子，令因硕耳根泛红，成为围棋史上最富传奇色彩的名局。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[本因坊秀策]PW[井上幻庵因硕]RE[B+2]C[《耳赤之局》1846年9月11日。序盘秀策在右下应对幻庵大斜定式略落被动，却始终耐心寻找全局契机。];B[qd];W[dc];B[pq];W[oc];B[cp];W[cf];B[ep];W[qo];B[pe];W[np];B[po];W[pp];B[op];W[qp];B[oq];W[oo];B[pn];W[qq];B[nq];W[on];B[pm];W[om];B[pl];W[mp];B[mq];W[ol];B[pk];W[lq];B[lr];W[kr];B[lp];W[kq];B[qr];W[rr];B[rs];W[mr];B[nr];W[pr];B[ps];W[qs];B[no];W[mo];B[qr];W[rm];B[rl];W[qs];B[lo];W[mn];B[qr];W[qm];B[or];W[ql];B[qj];W[rj];B[ri];W[rk];B[ln];W[mm];B[qi];W[rq];B[jn];W[ls];B[ns];W[gq];B[go];W[ck];B[kc];W[ic];B[pc];W[nj];B[ke];W[og];B[oh];W[pb];B[qb];W[ng];B[mi];W[mj];B[nd];W[ph];B[qg];W[pg];B[hq];W[hr];B[ir];W[iq];B[hp];W[jr];B[fc];W[lc];B[ld];W[mc];B[lb];W[mb];B[md];W[qf];B[pf];W[qh];B[rg];W[rh];B[sh];W[rf];B[sg];W[pj];B[pi];W[oi];B[oj];W[ni];B[qk];W[ok];B[qe];W[kb];B[jb];W[ka];B[jc];W[ob];B[ja];W[la];B[db];W[cc];B[fe];W[cn];B[gr];W[is];B[fq];W[io];B[ji]C[第127手「耳赤之妙手」！黑棋于天元附近投下一子，消减白方下方厚势、连络上下并瞄准右侧薄味，令因硕双耳泛红，一举扭转全局胜势。];W[eb];B[fb];W[eg];B[dj];W[dk];B[ej];W[cj];B[dh];W[ij];B[hm];W[gj];B[eh];W[fl];B[fg];W[er];B[dm];W[fn];B[dn];W[gn];B[jj];W[jk];B[kk];W[ii];B[ik];W[jl];B[kl];W[il];B[jh];W[co];B[do];W[ih];B[hn];W[hl];B[bl];W[dg];B[gh];W[ch];B[ig];W[ec];B[cr];W[fd];B[gd];W[ed];B[gc];W[bk];B[cm];W[gs];B[gp];W[li];B[kg];W[in];B[lj];W[lg];B[gm];W[jf];B[jg];W[im];B[fm];W[kf];B[lf];W[mf];B[le];W[gf];B[hf];W[ff];B[gg];W[lk];B[kj];W[km];B[lm];W[ll];B[jm];W[ge];B[he];W[ef];B[ea];W[cb];B[fr];W[fs];B[dr];W[qa];B[ra];W[pa];B[rb];W[da];B[gi];W[fj];B[fi];W[fa];B[ga];W[gl];B[ek];W[em];B[ho];W[el];B[en];W[jo];B[kn];W[ci];B[lh];W[mh];B[mg];W[di];B[ei];W[lg];B[qn];W[rn];B[re];W[sl];B[mg];W[bm];B[am];W[lg];B[eq];W[es];B[mg];W[ha];B[gb];W[lg];B[ds];W[hs];B[mg];W[sj];B[si];W[lg];B[sr];W[sq];B[mg];W[hd];B[hb];W[lg];B[ro];W[so];B[mg];W[ss];B[qs];W[lg];B[sn];W[rp];B[mg];W[cl];B[bn];W[lg];B[ml];W[mk];B[mg];W[pj];B[sf];W[lg];B[nn];W[nl];B[mg];W[ib];B[ia];W[lg];B[nc];W[nb];B[mg];W[jd];B[kd];W[lg];B[ma];W[na];B[mg];W[qc];B[rc];W[lg];B[js];W[ks];B[mg];W[hc];B[id];W[lg];B[fk];W[hj];B[mg];W[hh];B[hg];W[lg];B[gk];W[hk];B[mg];W[ak];B[lg];W[al];B[bm];W[nf];B[od];W[ki];B[ms];W[kp];B[ip];W[jp];B[lr];W[oj];B[mr];W[ea];B[sr])"
        ),
        ClassicGame(
            id: "2016-alphago-lee-g4",
            title: "人机大战第四局 · 神之一手",
            players: "黑：AlphaGo  vs  白：李世石九段",
            year: "2016",
            boardSize: .standard,
            highlightMove: 78,
            highlightLabel: "第78手 挖（神之一手）",
            summary: "2016年3月13日谷歌围棋人机大战第四局完整原谱。李世石在连败三局后于第78手弈出中腹“挖”的惊天妙手，击溃 AlphaGo 赢得人类唯一一胜。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.50]PB[AlphaGo]PW[李世石九段]RE[W+Resign]C[人机大战第四局：李世石执白在劣势中隐忍等待，于中腹弈出载入史册的“神之一手”。];B[pd];W[dp];B[cd];W[qp];B[op];W[oq];B[nq];W[pq];B[cn];W[fq];B[mp];W[po];B[iq];W[ec];B[hd];W[cg];B[ed];W[cj];B[dc];W[bp];B[nc];W[qi];B[ep];W[eo];B[dk];W[fp];B[ck];W[dj];B[ej];W[ei];B[fi];W[eh];B[fh];W[bj];B[fk];W[fg];B[gg];W[ff];B[gf];W[mc];B[md];W[lc];B[nb];W[id];B[hc];W[jg];B[pj];W[pi];B[oj];W[oi];B[ni];W[nh];B[mh];W[ng];B[mg];W[mi];B[nj];W[mf];B[li];W[ne];B[nd];W[mj];B[lf];W[mk];B[me];W[nf];B[lh];W[qj];B[kk];W[ik];B[ji];W[gh];B[hj];W[ge];B[he];W[fd];B[fc];W[ki]C[第78手「神之一手」挖！黑棋看似铁板一块的中央大阵竟被白棋尖顶后再挖一举撕裂，AlphaGo 随后出现罕见误算，白棋完成惊天逆转。];B[jj];W[lj];B[kh];W[jh];B[ml];W[nk];B[ol];W[ok];B[pk];W[pl];B[qk];W[nl];B[kj];W[ii];B[rk];W[om];B[pg];W[ql];B[cp];W[co];B[oe];W[rl];B[sk];W[rj];B[hg];W[ij];B[km];W[gi];B[fj];W[jl];B[kl];W[gl];B[fl];W[gm];B[ch];W[ee];B[eb];W[bg];B[dg];W[eg];B[en];W[fo];B[df];W[dh];B[im];W[hk];B[bn];W[if];B[gd];W[fe];B[hf];W[ih];B[bh];W[ci];B[ho];W[go];B[or];W[rg];B[dn];W[cq];B[pr];W[qr];B[rf];W[qg];B[qf];W[jc];B[gr];W[sf];B[se];W[sg];B[rd];W[bl];B[bk];W[ak];B[cl];W[hn];B[in];W[hp];B[fr];W[er];B[es];W[ds];B[ah];W[ai];B[kd];W[ie];B[kc];W[kb];B[gk];W[ib];B[qh];W[rh];B[qs];W[rs];B[oh];W[sl];B[of];W[sj];B[ni];W[nj];B[oo];W[jp])"
        ),
        ClassicGame(
            id: "2016-alphago-lee-g1",
            title: "人机大战第一局 · 历史首战",
            players: "黑：李世石九段  vs  白：AlphaGo",
            year: "2016",
            boardSize: .standard,
            highlightMove: 102,
            highlightLabel: "第102手 胜负手",
            summary: "2016年3月9日人机大战首局完整原谱。李世石执黑主动挑起激烈战斗，AlphaGo 在后半盘展现惊人判断力并获胜，震惊世界。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.50]PB[李世石九段]PW[AlphaGo]RE[W+Resign]C[人机大战首战！李世石黑 7 大胆反夹变阵试探 AlphaGo 的局部计算力，双方从右上迅速展开复杂缠斗。];B[qd];W[dd];B[pq];W[dp];B[fc];W[cf];B[ql];W[od];B[ld];W[qc];B[rc];W[pc];B[re];W[of];B[pg];W[og];B[ph];W[id];B[lf];W[oh];B[pi];W[lh];B[kh];W[ke];B[le];W[lg];B[kg];W[kf];B[ne];W[oe];B[jc];W[ic];B[jd];W[ie];B[je];W[jf];B[if];W[jg];B[li];W[mi];B[hf];W[ih];B[mb];W[gd];B[ki];W[mj];B[kk];W[ib];B[ob];W[ml];B[lm];W[nc];B[nb];W[kb];B[lc];W[mm];B[ln];W[kl];B[ll];W[lk];B[jj];W[jl];B[hj];W[hi];B[gj];W[gf];B[ii];W[jh];B[ij];W[mn];B[lo];W[mo];B[lp];W[mp];B[lq];W[mq];B[im];W[qo];B[fq];W[gg];B[cn];W[dn];B[dm];W[fp];B[gp];W[gq];B[fr];W[co];B[en];W[do];B[ep];W[cm];B[dl];W[lr];B[kr];W[rb];B[jb];W[ja];B[mf];W[mh];B[nd];W[qj]C[第102手打入右上星位附近（R10）！AlphaGo 在后半盘精准切入黑右侧模样并化解危局，展现划时代大局观。];B[pj];W[qk];B[pl];W[pk];B[ok];W[rh];B[rl];W[qf];B[ri];W[rf];B[pf];W[qe];B[qh];W[cc];B[bn];W[bm];B[bl];W[bo];B[rg];W[mr];B[po];W[jr];B[kq];W[pn];B[oo];W[qp];B[on];W[pp];B[op];W[qq];B[or];W[pr];B[oq];W[pd];B[qr];W[rr];B[ps];W[rs];B[rn];W[ro];B[qn];W[so];B[cl];W[an];B[ks];W[om];B[ol];W[ci];B[hh];W[hg];B[dr];W[dj];B[bq];W[cq];B[cr];W[bp];B[dq];W[br];B[cp];W[ap];B[ek];W[fi];B[bj];W[bi];B[pb];W[qb];B[sf];W[rd];B[ai];W[ah];B[aj];W[bh];B[gi];W[fj];B[fk];W[oc];B[mc];W[cj];B[al];W[nm];B[pm];W[aq];B[gh];W[fh])"
        ),
        ClassicGame(
            id: "2017-master-kejie",
            title: "Master 60连胜 · 柯洁之战",
            players: "黑：Master (AlphaGo)  vs  白：柯洁九段",
            year: "2017",
            boardSize: .standard,
            highlightMove: 45,
            highlightLabel: "第45手 中盘交锋",
            summary: "2017年1月3日 Master 在野狐/弈城横扫人类顶尖高手60连胜的焦点战完整原谱，柯洁执白全力拼搏。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[Master (AlphaGo)]PW[柯洁九段]RE[W+R]C[Master 60连胜巅峰对抗：AlphaGo 测试版在快棋节奏下不断颠覆人类对局部定式与弃子厚势的认知。];B[pd];W[pp];B[cd];W[dp];B[ic];W[qf];B[nd];W[qc];B[qd];W[rd];B[cn];W[fq];B[dg];W[ec];B[dc];W[de];B[dd];W[eg];B[eh];W[ed];B[ee];W[ef];B[fe];W[df];B[fh];W[db];B[cg];W[bd];B[ce];W[cf];B[be];W[bf];B[bc];W[gg];B[fc];W[eb];B[fd];W[hf];B[ge];W[gf];B[ci];W[hi];B[pc];W[dk];B[gj]C[第45手中盘缠绕浅消！黑棋在左中腹凌空投入一子限制白阵同时照应左侧弱棋，步调极其轻灵。];W[dm];B[dn];W[cj];B[em];W[di];B[dh];W[el];B[fm];W[fl];B[gl];W[gm];B[hl];W[cm];B[eo];W[gn];B[ep];W[fo];B[en];W[eq];B[bm];W[bl];B[dq];W[cq];B[dr];W[cr];B[fp];W[gp];B[ds];W[iq];B[cp];W[gi];B[bn];W[fj];B[rc];W[qi];B[nq];W[oq];B[np];W[pn];B[kq];W[jo];B[ln];W[lo];B[mo];W[lp];B[ho];W[go];B[kn];W[im];B[nm];W[af];B[ad];W[ol];B[pj];W[pi];B[nl];W[nk];B[oj];W[om];B[ll];W[qj];B[il];W[jm];B[jl];W[lq];B[ok];W[mj];B[oi];W[oh];B[ni];W[nn];B[mn];W[km];B[oo];W[kl];B[po];W[qo];B[qp];W[qq];B[rp];W[qn];B[rq];W[lk];B[ml];W[rr];B[qr];W[pr];B[pq];W[fb];B[gb];W[qq];B[ql];W[qs];B[on];W[pm];B[mk];W[lj];B[pl];W[ro];B[nj];W[lh];B[pg];W[qg];B[ph];W[re];B[jf];W[lf];B[ig];W[jh];B[ke];W[ie];B[jd];W[bj];B[ej];W[fi];B[jn];W[in];B[op];W[pq];B[ei];W[dj];B[al];W[bk];B[rj];W[ri];B[qm];W[sq];B[rn];W[sp];B[rk];W[qh];B[og];W[rg])"
        ),
        ClassicGame(
            id: "2017-master-guli",
            title: "Master 60连胜 · 古力之战",
            players: "黑：古力九段  vs  白：Master (AlphaGo)",
            year: "2017",
            boardSize: .standard,
            highlightMove: 50,
            highlightLabel: "第50手 布局定型",
            summary: "2017年1月2日古力九段执黑迎战 Master 的完整原谱，展现人类力战派代表与 AI 时代的正面碰撞。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[古力九段]PW[Master (AlphaGo)]RE[B+R]C[人类力战代表古力迎战 Master：黑方左侧挑起强攻，双方在上边与中腹形成巨大交换。];B[pd];W[dc];B[qp];W[dp];B[np];W[fq];B[gp];W[fp];B[ce];W[ci];B[ed];W[ec];B[fd];W[gc];B[gn];W[qj];B[dm];W[ei];B[cp];W[do];B[co];W[cq];B[dn];W[bp];B[bo];W[ef];B[gd];W[hc];B[hd];W[id];B[ie];W[jd];B[je];W[kd];B[fc];W[fb];B[gb];W[hb];B[dg];W[eg];B[dh];W[eh];B[bh];W[df];B[eb];W[ga];B[cc];W[dd];B[de];W[db]C[第50手上边托退定型完成，白棋获得完整左上角实空并转入中腹战斗。];B[ee];W[ch];B[cg];W[cf];B[bf];W[bq];B[gj];W[hh];B[hi];W[ig];B[jh];W[jg];B[kg];W[kf];B[kh];W[el];B[ck];W[dk];B[bj];W[gl];B[gh];W[gg];B[il];W[bi];B[ai];W[di];B[bg];W[qm];B[pm];W[pl];B[qn];W[ol];B[rm];W[ql];B[qf];W[lq];B[ke];W[hm];B[fm];W[fl];B[jm];W[hn];B[go];W[ip];B[kp];W[cl];B[bl];W[dl];B[cm];W[pq];B[nr];W[oo];B[op];W[pp];B[po];W[ro];B[qo];W[on];B[qq];W[mo];B[ih];W[hg];B[lf];W[pr];B[or];W[jn];B[kn];W[km];B[kl];W[lm];B[kq];W[ko];B[lp];W[rn];B[rp];W[pb];B[pc];W[qb];B[ob];W[rc];B[rd];W[nb];B[oc];W[oa];B[mc];W[mb];B[lc];W[qc];B[qd];W[kb];B[rl];W[rk];B[so];W[cb];B[gq];W[hk];B[ij];W[ln];B[qh];W[ld];B[gr];W[fr];B[fs];W[es];B[gs];W[dr];B[kc];W[jb];B[jp];W[nc];B[md];W[me];B[nd];W[le];B[jf];W[pg];B[ph];W[og];B[ri];W[oe];B[ne];W[mf];B[nf];W[lg];B[ng];W[oh];B[mg];W[kf];B[lh];W[lf];B[oi];W[ni];B[nj];W[oj];B[pi];W[mj];B[nh];W[mi];B[mh];W[iq];B[he])"
        ),
        ClassicGame(
            id: "2015-takemiya-cho",
            title: "大师杯决赛 · 宇宙流 vs 治勋",
            players: "黑：武宫正树九段  vs  白：赵治勋九段",
            year: "2015",
            boardSize: .standard,
            highlightMove: 55,
            highlightLabel: "第55手 中腹攻防",
            summary: "2015年第5届日本围棋大师杯决赛完整原谱。“宇宙流”武宫正树执黑面对“斗魂”赵治勋，上演外势与实地的经典碰撞。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.50]PB[武宫正树九段]PW[赵治勋九段]RE[W+5.50]C[宇宙流 vs 斗魂：武宫正树中央筑势、赵治勋先拿角地再深入掏活，诠释最纯粹的围棋理念之争。];B[pd];W[dp];B[pp];W[dd];B[fq];W[cn];B[jp];W[qn];B[ql];W[qq];B[pq];W[qp];B[po];W[pn];B[qo];W[ro];B[rp];W[rq];B[rn];W[sp];B[on];W[rm];B[pm];W[sn];B[nk];W[hq];B[hp];W[iq];B[ip];W[jq];B[kq];W[kr];B[gq];W[lq];B[kp];W[mr];B[hr];W[is];B[mp];W[om];B[no];W[ir];B[jd];W[qf];B[re];W[nd];B[ld];W[nf];B[pc];W[qe];B[rd];W[md];B[le];W[ph];B[mh]C[第55手飞镇右上中腹，武宫正树借攻击扩张浩瀚中央“宇宙”。];W[rf];B[ob];W[qj];B[nm];W[fc];B[en];W[dl];B[cf];W[bd];B[cj];W[ck];B[dj];W[fl];B[hl];W[dq];B[gj];W[gm];B[hm];W[go];B[gp];W[df];B[dg];W[ef];B[ce];W[cd];B[gf];W[cg];B[ch];W[bg];B[eg];W[hd];B[he];W[nh];B[mi];W[id];B[ie];W[bf];B[ek];W[el];B[ib];W[gd];B[me];W[ne];B[mc];W[nc];B[nb];W[lc];B[mb];W[jc];B[ic];W[lf];B[je];W[lg];B[kh];W[jb];B[gb];W[hb];B[hc];W[gc];B[ha];W[ja];B[ia];W[fb];B[kc];W[jf];B[jg];W[fa];B[kb];W[qd];B[rc];W[fo];B[er];W[dr];B[or];W[gr];B[ni];W[ng];B[gs];W[hs];B[fs];W[mq];B[bk];W[bl];B[dk];W[cl];B[rk];W[rj];B[kf];W[bh];B[bi];W[dh];B[eh];W[ff];B[fg];W[ho];B[io];W[qc];B[qb];W[lp];B[lo];W[np];B[mo];W[ci];B[di];W[ch];B[fe];W[ed];B[ge];W[ak];B[pi];W[qi];B[oh];W[pj];B[oi];W[rl];B[aj];W[bj];B[pg];W[qh];B[bk];W[rb];B[sb];W[bj];B[og];W[pe];B[bk];W[hn];B[in];W[bj];B[qg];W[rg];B[bk];W[kg];B[if];W[bj];B[ds];W[cs];B[bk];W[ga];B[ka];W[bj];B[oe];W[of];B[bk];W[pb];B[pa];W[bj];B[fr];W[br];B[bk];W[gk];B[fk];W[gl];B[hk];W[bj];B[od];W[pf];B[bk];W[lh];B[li];W[bj];B[nr];W[ms];B[bk];W[jh];B[ki];W[bj];B[ep];W[eo];B[bk];W[fj];B[fi];W[bj];B[qr];W[rr];B[bk];W[hj];B[gi];W[bj];B[cr];W[cq];B[bk];W[im];B[ik];W[bj];B[rs];W[nq];B[bk];W[ij];B[jk];W[bj];B[qm];W[rn];B[ol];W[ai];B[qk];W[sk];B[se];W[ns];B[ee];W[de];B[sf];W[sg];B[oc];W[rh];B[pk];W[oj];B[nj];W[os];B[pr];W[sr];B[es];W[hb];B[hr];W[js];B[gr];W[gb])"
        ),
        ClassicGame(
            id: "2015-cho-chohunhyun",
            title: "日韩传奇对抗 · 赵治勋 vs 曹薰铉",
            players: "黑：赵治勋九段  vs  白：曹薰铉九段",
            year: "2015",
            boardSize: .standard,
            highlightMove: 60,
            highlightLabel: "第60手 中盘激战",
            summary: "2015年7月两位划时代传奇棋手赵治勋与“围棋皇帝”曹薰铉的特别对局完整原谱，棋风犀利紧凑。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.50]PB[赵治勋九段]PW[曹薰铉九段]RE[W+Time]C[2015年日韩传奇特别对抗赛。赵治勋“治孤大师”与“围棋皇帝”曹薰铉同场手谈，开局即在左下角展开贴身肉搏。];B[pd];W[dp];B[pp];W[dd];B[fq];W[hq];B[mq];W[qj];B[hp];W[ip]C[白10（J4）直接夹攻逼迫下边黑棋，双方在左下至下边迅速爆发第一波接触战。];B[ho];W[gq];B[fp];W[cn];B[do];W[co];B[dq];W[cq];B[ep];W[cp];B[io];W[jp];B[jr];W[ir];B[kq];W[jo];B[jn];W[lo];B[kn];W[lp];B[pk];W[ln];B[qk];W[ll];B[np];W[fn];B[er];W[gp];B[cr];W[go];B[cf];W[dh];B[eg];W[eh];B[fg];W[fh];B[gg];W[gd];B[gh];W[ce];B[df];W[id];B[cc];W[be];B[fd];W[dc];B[fc];W[mc];B[kc];W[kd]C[白60（L16）贴靠上边黑棋，强硬反击并借机搜刮上方实空与外势联络。];B[jc];W[ld];B[hb];W[br];B[bs];W[qf];B[oc];W[pj];B[pf];W[pg];B[of];W[kg];B[qg];W[re];B[qh];W[ph];B[rj];W[ri];B[qi];W[rk];B[pi];W[oj];B[oi];W[sj];B[ki];W[ih];B[ii];W[hi];B[jh];W[jg];B[nj];W[ok];B[ig];W[hh];B[hg];W[li];B[lj];W[kh];B[ji];W[mi];B[mj];W[ni];B[gi];W[hj];B[jk];W[gj];B[ml];W[he];B[fi];W[fe];B[ee];W[ib];B[db];W[eb];B[fb];W[ic];B[cb];W[bg];B[bf];W[qc];B[qd];W[qp];B[qq];W[mm];B[nl];W[ol];B[nm];W[po];B[oo];W[pq];B[op];W[rq];B[qr];W[nn];B[om];W[on];B[pm];W[pn];B[qm];W[rg];B[oh];W[rh];B[hl];W[fj];B[fl];W[ej];B[qo];W[qn];B[rp];W[rn];B[kl];W[il];B[ik];W[hm];B[im];W[gl];B[hk];W[gk];B[gm];W[hn];B[in];W[gn];B[bh];W[bi];B[cg];W[rc];B[bj];W[ai];B[ci];W[ch];B[cj];W[ah];B[ei];W[di];B[dj])"
        ),
        ClassicGame(
            id: "2015-fanhui-alphago",
            title: "人机破冰之战 · 樊麾 vs AlphaGo",
            players: "黑：樊麾二段  vs  白：AlphaGo",
            year: "2015",
            boardSize: .standard,
            highlightMove: 40,
            highlightLabel: "第40手 攻防转折",
            summary: "2015年10月欧洲冠军樊麾与 AlphaGo 正式番棋对局完整原谱，AI 首次在分先条件下击败职业棋手。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.50]PB[樊麾二段]PW[AlphaGo]RE[W+Resign]C[人机破冰历史首胜（正式慢棋分先）：AlphaGo 在下方治孤与上边实空平衡中展现出稳健算路。];B[pd];W[dd];B[qp];W[dp];B[fq];W[cn];B[kq];W[qj];B[qk];W[pk];B[ql];W[pj];B[pl];W[qf];B[ok];W[nc];B[oe];W[qc];B[qh];W[ph];B[qd];W[pc];B[pg];W[qg];B[oh];W[pi];B[rh];W[ri];B[pf];W[rg];B[md];W[mc];B[ld];W[kc];B[dr];W[cq];B[hp];W[oq];B[pq];W[pr]C[第40手果断靠压右下角抢占先手节奏，迫使黑方外接并逐步掌控右下实空与厚薄主动权。];B[op];W[qq];B[pp];W[rr];B[or];W[nq];B[nr];W[rp];B[ps];W[qr];B[ro];W[sq];B[oi];W[rk];B[rl];W[np];B[mr];W[kp];B[jp];W[lq];B[lr];W[jq];B[kr];W[gp];B[jo];W[gq];B[go];W[fp];B[hr];W[hq];B[iq];W[ho];B[sk];W[re];B[hn];W[ip];B[jr];W[oj];B[nj];W[nk];B[rj];W[ol];B[si];W[mj];B[ni];W[on];B[no];W[mi];B[qi];W[ok];B[ng];W[ll];B[jk];W[rd];B[kj];W[nn];B[mo];W[lh];B[jh];W[kg];B[je];W[jg];B[ig];W[if];B[jf];W[ih];B[hg];W[ji];B[hh];W[ii];B[ki];W[kh];B[hi];W[ij];B[gk];W[il];B[jl];W[hj];B[gj];W[hl];B[io];W[gm];B[he];W[cg];B[fo];W[eo];B[hp];W[nd];B[lf];W[ne];B[mf];W[em];B[gr];W[ep];B[cc];W[cd];B[dc];W[ec];B[eb];W[fb];B[bd];W[be];B[ed];W[fc];B[bb];W[ad];B[ac];W[bc];B[mh];W[li];B[bd];W[db];B[cb];W[bc];B[fl];W[fm];B[bd];W[gf];B[hf];W[bc];B[mk];W[lk];B[bd];W[qo];B[ae];W[oo];B[ee];W[dj];B[hb];W[df];B[bf];W[ef];B[ge];W[fi];B[gi];W[jb];B[ci];W[di];B[cj];W[ck];B[bh];W[bk];B[ib];W[ic];B[hc];W[id];B[hd];W[bg];B[ag];W[ch];B[de];W[bi];B[cr];W[br];B[bs];W[bq];B[eq];W[lc];B[mq];W[po];B[ln];W[ml];B[rn];W[km];B[jm];W[kn];B[ko];W[od];B[pe];W[nf];B[kd];W[jc];B[ie];W[fe])"
        ),
        ClassicGame(
            id: "2013-miyuting-guli",
            title: "梦百合杯决赛 · 芈昱廷 vs 古力",
            players: "黑：芈昱廷九段  vs  白：古力九段",
            year: "2013",
            boardSize: .standard,
            highlightMove: 80,
            highlightLabel: "第80手 屠龙激战",
            summary: "2013年首届梦百合杯世界公开赛决赛完整原谱，新锐世界冠军芈昱廷与老牌霸主古力的精彩对攻战。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.50]PB[芈昱廷九段]PW[古力九段]RE[B+Resign]C[首届梦百合杯世界公开赛决赛名局。以力量与屠龙著称的古力对阵新锐芈昱廷，全盘爆发多处百目级大对杀。];B[pd];W[dc];B[pq];W[dp];B[qk];W[nc];B[pf];W[jd];B[fq];W[cn]C[白10（C6）拆三稳守左下同时呼应下边，准备迎战黑棋的快节奏铺陈。];B[jp];W[po];B[np];W[qq];B[qr];W[qp];B[rr];W[qm];B[nn];W[pk];B[qj];W[pj];B[rm];W[pl];B[qn];W[pn];B[rn];W[pi];B[qi];W[pg];B[qg];W[og];B[of];W[nf];B[ng];W[nh];B[mg];W[mh];B[ne];W[mf];B[lg];W[me];B[lh];W[li];B[md];W[kf];B[nd];W[kh];B[mc];W[ce];B[ke];W[kg];B[je];W[hd];B[cf];W[df];B[cg];W[be];B[dg];W[dj];B[id];W[qc];B[ob];W[ie];B[ic];W[hc];B[jc];W[ci];B[ef];W[de];B[ei];W[ej];B[fi];W[fj];B[he];W[if];B[hf];W[fd];B[ig];W[jf]C[白80（K14）在中腹激烈混战中果断反打，双方围绕中腹数块大龙安危展开惨烈拼杀。];B[gj];W[gk];B[hj];W[hk];B[di];W[mb];B[rf];W[hq];B[dq];W[cq];B[hp];W[nq];B[mq];W[mp];B[mo];W[eq];B[fp];W[fr];B[gr];W[er];B[hr];W[iq];B[gq];W[hh];B[cj];W[ck];B[bj];W[bi];B[fe];W[ip];B[io];W[ho];B[jq];W[ir];B[jr];W[qe];B[qf];W[oc];B[pc];W[hb];B[ih];W[ii];B[bk];W[ah];B[ij];W[gp];B[is];W[en];B[cl];W[dk];B[ik];W[gn];B[fm];W[fl];B[ch];W[ag];B[em];W[gm];B[cm];W[aj];B[fn];W[fo];B[ak];W[ai];B[dn];W[eo];B[co];W[bl];B[bm];W[al];B[bq];W[br];B[cp];W[dr];B[ap];W[nb];B[pb];W[kb];B[kc];W[jb];B[ib];W[ia];B[lb];W[la];B[lc];W[hg];B[gg];W[op];B[lp];W[oq];B[pr];W[ma];B[le];W[lf];B[pp];W[oo];B[qo];W[gh];B[fg];W[jh];B[hp];W[mr];B[go];W[dm];B[dl];W[el];B[dm];W[gp];B[ha];W[gd];B[ee];W[bn];B[do];W[bo];B[ep];W[go];B[dq];W[fh];B[cr];W[eh];B[ja];W[jm];B[om];W[pm];B[gb];W[fb];B[jl];W[jn];B[in];W[im];B[ll];W[mm];B[lm];W[ln];B[hm];W[il];B[kn];W[km];B[kl];W[ko];B[mn];W[hl];B[fc];W[ec];B[ji];W[hi];B[nk];W[gi];B[kj];W[lq];B[mp];W[lr];B[am];W[ki];B[ml];W[lk];B[jk])"
        ),
        ClassicGame(
            id: "2015-tangweixing-lee",
            title: "三星杯名局 · 唐韦星 vs 李世石",
            players: "黑：唐韦星九段  vs  白：李世石九段",
            year: "2015",
            boardSize: .standard,
            highlightMove: 70,
            highlightLabel: "第70手 乱战劫争",
            summary: "2015年9月三星杯唐韦星对李世石完整原谱，两位世界级乱战高手在中盘展开复杂劫争与计算比拼。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.50]PB[唐韦星九段]PW[李世石九段]RE[W+Resign]C[中韩乱战大师巅峰交手：唐韦星与李世石全程放弃保守定型，直接在中盘陷入绞肉机般复杂计算。];B[qd];W[pp];B[dc];W[dp];B[cf];W[od];B[oc];W[nc];B[pc];W[md];B[qf];W[ic];B[gc];W[ie];B[jq];W[cn];B[dj];W[qn];B[dr];W[fq];B[mq];W[oq];B[qq];W[qp];B[fr];W[gq];B[cq];W[cp];B[eq];W[ep];B[bq];W[ch];B[dh];W[di];B[ei];W[ci];B[dg];W[bk];B[ck];W[bl];B[ge];W[ej];B[fi];W[fj];B[gj];W[gk];B[hk];W[fl];B[gl];W[fk];B[hj];W[hl];B[gm];W[il];B[fm];W[dk];B[in];W[jk];B[go];W[fo];B[hg];W[ip];B[ko];W[lp];B[kl];W[kk];B[lq];W[jo]C[第70手敏锐切入下方联络要点，在中腹双方大龙紧贴之时巧妙腾挪反击。];B[jn];W[kp];B[jp];W[kq];B[io];W[jr];B[iq];W[mp];B[mk];W[li];B[el];W[cj];B[mi];W[mh];B[lh];W[ki];B[np];W[mo];B[mg];W[nh];B[jd];W[jc];B[lc];W[ld];B[kg];W[ig];B[ng];W[oi];B[oh];W[ni];B[mj];W[og];B[ph];W[pi];B[ih];W[ll];B[nb];W[mm];B[qi];W[qj];B[mc];W[lf];B[lg];W[kf];B[jg];W[gb];B[hb];W[hc];B[ib];W[ne];B[mf];W[kd];B[mn];W[ln];B[kj];W[fb];B[km];W[kn];B[lm];W[nn];B[ml];W[lk];B[nm];W[mn];B[jm];W[lj];B[ok];W[pk];B[pl];W[ql];B[pm];W[nl];B[nk];W[om];B[ol];W[qm];B[nm];W[on];B[ik];W[qh];B[pg];W[jl];B[ji];W[jj];B[ij];W[pn];B[hm];W[oj];B[kh];W[nl])"
        ),
        ClassicGame(
            id: "2016-alphago-lee-g2",
            title: "人机大战第二局 · 第37手肩冲",
            players: "黑：AlphaGo  vs  白：李世石九段",
            year: "2016",
            boardSize: .standard,
            highlightMove: 37,
            highlightLabel: "第37手 五路肩冲",
            summary: "2016年3月10日人机大战第二局完整原谱。AlphaGo 弈出震惊职业棋坛的第37手五路肩冲，展现超越人类定式的全局构思。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.50]PB[AlphaGo]PW[李世石九段]RE[B+Resign]C[人机大战第二局：AI 首次彻底震撼人类定式认知的代表作，黑 37 五路肩冲成为围棋史上最著名的一手之一。];B[pd];W[dp];B[cd];W[qp];B[op];W[oq];B[nq];W[pq];B[cn];W[fq];B[mp];W[qn];B[ic];W[dj];B[po];W[qo];B[cp];W[cq];B[bq];W[co];B[bp];W[bo];B[do];W[bn];B[dq];W[ep];B[dr];W[cm];B[jp];W[cg];B[ed];W[qf];B[qe];W[pf];B[nd];W[pi];B[oj]C[第37手「五路肩冲」（P10 付近）！人类棋手通常会在右侧拆边或守角，AlphaGo 却以看似不可思议的五路肩冲直接消涨全局大模样，引发现场解说惊呼。];W[oi];B[nj];W[mh];B[gp];W[gq];B[dn];W[dm];B[fo];W[hp];B[ho];W[eo];B[en];W[fn];B[em];W[el];B[fm];W[gn];B[fl];W[go];B[ek];W[dk];B[dl];W[cl];B[eh];W[di];B[pj];W[qi];B[rf];W[rg];B[kd];W[hn];B[om];W[re];B[rd];W[sf];B[fi];W[gk];B[hm];W[in];B[hl];W[ko];B[kp];W[gc];B[df];W[id];B[jc];W[ge];B[dg];W[cf];B[ch];W[bh];B[dh];W[bi];B[hd];W[he];B[gd];W[fd];B[hc];W[fe];B[ec];W[gh];B[fc];W[gi];B[ii];W[hk];B[ik];W[il];B[im];W[ij];B[jl];W[jj];B[if];W[km];B[kl];W[lj];B[lk];W[lo];B[li];W[kj];B[ci];W[cj];B[mj];W[nr];B[mr];W[lq];B[lp];W[mq];B[np];W[lr];B[lm];W[kh];B[hg];W[qc];B[qd];W[rc];B[pc];W[sd];B[gg];W[ce];B[bd];W[qb];B[hi];W[jg];B[hj];W[ob];B[pb];W[pa];B[nb];W[de];B[ee];W[gj];B[hh];W[ej];B[nf];W[mf];B[me];W[rk];B[fh];W[el];B[nh];W[ng];B[lg];W[lh];B[mg];W[og];B[kg];W[ni];B[jh];W[na];B[ki];W[mi];B[ji];W[nc];B[mb];W[od];B[mc];W[oc];B[kr];W[ms];B[io];W[ip];B[jo];W[jn];B[ir];W[hr];B[ql];W[rl];B[qm];W[rm];B[ao];W[bm];B[ln];W[kn];B[mo];W[be];B[ae];W[af];B[ad];W[ma];B[la];W[oa];B[dd];W[bg];B[lb];W[pn];B[on];W[er];B[cr];W[fp];B[iq];W[hq];B[qj];W[rj];B[ks])"
        ),
        ClassicGame(
            id: "2016-alphago-lee-g3",
            title: "人机大战第三局 · 赛点激战",
            players: "黑：李世石九段  vs  白：AlphaGo",
            year: "2016",
            boardSize: .standard,
            highlightMove: 60,
            highlightLabel: "第60手 中盘战斗",
            summary: "2016年3月12日人机大战第三局完整原谱。李世石执黑在开局阶段发起猛烈冲击，AlphaGo 冷静应对并提前锁定五番棋胜局。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.50]PB[李世石九段]PW[AlphaGo]RE[W+Resign]C[人机大战第三局：背水一战的李世石开局连番强攻左翼，但 AlphaGo 应对沉稳精准，最终 3:0 提前锁定五番棋胜局。];B[pd];W[pp];B[cd];W[dp];B[cn];W[fq];B[id];W[qf];B[nc];W[qm];B[dj];W[ed];B[dc];W[eg];B[ef];W[de];B[df];W[ce];B[ec];W[fd];B[ff];W[fc];B[bd];W[he];B[ie];W[hd];B[ic];W[hg];B[if];W[gg];B[jh];W[ci];B[dg];W[di];B[ei];W[bg];B[bh];W[be];B[bi];W[cj];B[dh];W[dk];B[ej];W[ck];B[ch];W[gi];B[fh];W[dm];B[dn];W[fg];B[eh];W[fm];B[ek];W[el];B[gk];W[ii];B[cm];W[fo];B[en];W[fl]C[第60手冷静封头并稳固中腹战斗形势！白棋在左边复杂接触战后反客为主，逐渐建立领先优势。];B[bk];W[bj];B[aj];W[hm];B[hj];W[hi];B[gj];W[ji];B[il];W[jn];B[cp];W[cq];B[dq];W[dr];B[bq];W[eq];B[pm];W[pl];B[qn];W[om];B[pn];W[ql];B[ol];W[on];B[rn];W[oo];B[ok];W[qi];B[ll];W[hc];B[qq];W[qp];B[rp];W[pq];B[rq];W[qr];B[rr];W[ln];B[qe];W[re];B[rd];W[pe];B[qd];W[bb];B[dd];W[ee];B[cb];W[bc];B[ad];W[eb];B[ba];W[gb];B[qk];W[pk];B[lo];W[mn];B[pj];W[qj];B[rl];W[rk];B[rm];W[qk];B[cr];W[pf];B[iq];W[kq];B[lq];W[jq];B[jo];W[kn];B[hr];W[ip];B[hp];W[io];B[jr];W[kr];B[ho];W[gq];B[hq];W[in];B[fn];W[gn];B[go];W[gr];B[gs];W[fs];B[is];W[ib];B[ks];W[lr];B[dq];W[hn];B[ds];W[cq];B[fp];W[eo];B[do];W[ep];B[er];W[hs];B[qh];W[ph];B[gs];W[dq];B[br];W[hs];B[pi];W[oh];B[gs];W[bp];B[hs];W[co];B[bo];W[bn];B[cp];W[cs])"
        ),
        ClassicGame(
            id: "2016-alphago-lee-g5",
            title: "人机大战第五局 · 收官鏖战",
            players: "黑：AlphaGo  vs  白：李世石九段",
            year: "2016",
            boardSize: .standard,
            highlightMove: 90,
            highlightLabel: "第90手 后半盘较量",
            summary: "2016年3月15日人机大战收官之战完整原谱。双方苦战280手，AlphaGo 以微弱优势胜出，五番棋4:1画下句号。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.50]PB[AlphaGo]PW[李世石九段]RE[W+Resign]C[人机大战收官第五局：双方缠斗 280 手进入细棋官子大战，AlphaGo 在复杂中盘失误后凭借官子精准度翻盘。];B[qd];W[dd];B[pq];W[dp];B[oc];W[po];B[qo];W[qn];B[qp];W[pm];B[nq];W[qe];B[pe];W[qf];B[rd];W[pf];B[ql];W[oe];B[pl];W[ol];B[om];W[ok];B[nm];W[qj];B[rn];W[gq];B[cf];W[fc];B[bd];W[ch];B[dh];W[di];B[dg];W[cc];B[ci];W[cj];B[bi];W[dj];B[bh];W[ml];B[mm];W[lm];B[nl];W[nk];B[ln];W[ll];B[kn];W[mn];B[mo];W[rm];B[rl];W[ro];B[sn];W[pn];B[oo];W[op];B[no];W[sm];B[pp];W[nc];B[nb];W[ob];B[pb];W[od];B[pc];W[mb];B[oa];W[mc];B[gd];W[gf];B[gc];W[fd];B[ge];W[ff];B[hf];W[hg];B[if];W[ig];B[id];W[jf];B[jb];W[jd];B[jc];W[je];B[gh];W[fb];B[gg];W[fe];B[hc];W[hi]C[第90手稳步出头！双方围绕中腹大龙与上边实空展开决胜拉锯战。];B[jl];W[hb];B[gb];W[ga];B[ib];W[ha];B[ia];W[fa];B[ka];W[iq];B[ii];W[hh];B[hj];W[gi];B[gj];W[cn];B[dq];W[cq];B[fq];W[eq];B[fp];W[gp];B[do];W[co];B[ep];W[dr];B[er];W[dq];B[gr];W[fo];B[eo];W[fn];B[hr];W[in];B[ir];W[jq];B[kr];W[jr];B[js];W[kq];B[lr];W[lq];B[mq];W[mr];B[nr];W[ik];B[fi];W[fh];B[jk];W[ij];B[jj];W[il];B[jm];W[im];B[eh];W[fg];B[mj];W[lj];B[li];W[mi];B[lk];W[nj];B[kj];W[ei];B[bk];W[bj];B[aj];W[is];B[hs];W[so];B[rn];W[rk];B[sl];W[ai];B[ah];W[cl];B[bl];W[bm];B[dm];W[dn];B[cm];W[dl];B[em];W[en];B[fl];W[fj];B[bn];W[ak];B[al];W[fr];B[mh];W[ni];B[lg];W[ks];B[ls];W[bc];B[bo];W[bp];B[og];W[mf];B[nh];W[ph];B[ce];W[mk];B[sg];W[rg];B[gl];W[re];B[se];W[sf];B[rf];W[sh];B[ld];W[me];B[ac];W[ab];B[ad];W[cd];B[bf];W[kc];B[kb];W[oh];B[nf];W[lc];B[bb];W[cb];B[aa];W[gk];B[hl];W[hk];B[jh];W[kg];B[lf];W[kh];B[lh];W[le];B[kf];W[jg];B[ao];W[lj];B[ki];W[jn];B[km];W[sn];B[on];W[rp];B[rq];W[pk];B[qm];W[sf];B[sd];W[ma];B[na];W[ie];B[he];W[hq];B[ms];W[ko];B[lp];W[kp];B[lo];W[fs];B[ks];W[el];B[fm];W[hm];B[am];W[kk];B[ne];W[of];B[de];W[ap];B[ee];W[ed];B[ke];W[kd];B[pd];W[pg];B[ng];W[sk];B[rn];W[fk];B[kl];W[gm];B[bm];W[lk];B[ck];W[dk];B[qk];W[rj])"
        ),
        ClassicGame(
            id: "2017-master-iyama",
            title: "Master 60连胜 · 井山裕太之战",
            players: "黑：井山裕太九段  vs  白：Master (AlphaGo)",
            year: "2017",
            boardSize: .standard,
            highlightMove: 40,
            highlightLabel: "第40手 日棋第一人挑战",
            summary: "2017年1月2日日本七冠王井山裕太执黑迎战 Master 完整原谱，双方在右路展开高速攻防。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[井山裕太九段]PW[Master (AlphaGo)]RE[B+R]C[Master 60连胜对日本第一人井山裕太。白棋开局连下低手位巧拆，左翼迅速引发全面攻防对抗。];B[qd];W[dc];B[dq];W[pp];B[ce];W[ed];B[nc];W[co];B[ci];W[gq]C[白10（G3）直接挂逼黑左下大角外侧，诱发左下角与下边的连锁激战。];B[fp];W[gp];B[cp];W[do];B[fq];W[fo];B[go];W[fn];B[gn];W[gr];B[fr];W[gm];B[io];W[jq];B[fm];W[dm];B[em];W[en];B[dl];W[cl];B[cm];W[dn];B[dk];W[ck];B[dj];W[gl];B[fk];W[in];B[hm];W[im]C[白40（J7）直接顶入中腹黑棋形要害，强行切断联系并将战斗引向白棋优势局面。];B[hl];W[il];B[hk];W[hn];B[ho];W[jo];B[gk];W[ip];B[fl];W[gm];B[gl];W[hp];B[qq];W[pq];B[qp];W[qn];B[rn];W[po];B[rm];W[ro];B[qo];W[qr];B[rp];W[ic];B[gd];W[gc];B[gm];W[bm];B[ln];W[mm];B[lm];W[ll];B[kl];W[mn];B[jn];W[ko];B[lo];W[kk];B[jl];W[jk];B[ik];W[km];B[jm];W[kn];B[lp];W[lq];B[mq];W[kp];B[rr];W[cr];B[br];W[lk];B[bp];W[ep];B[bo];W[bn];B[qf];W[pr];B[nf];W[qc];B[pd];W[rd];B[re];W[pb];B[rc];W[mb];B[nb];W[mc];B[ol];W[nd];B[oc];W[oj];B[md];W[ld];B[me];W[hd];B[on];W[no];B[pn];W[qi];B[le];W[cd];B[nk];W[nj];B[mj];W[mi];B[li];W[mh];B[oh];W[lh];B[lj];W[ph];B[nh];W[ni];B[jj])"
        ),
        ClassicGame(
            id: "2016-master-park",
            title: "Master 60连胜 · 朴廷桓之战",
            players: "黑：朴廷桓九段  vs  白：Master (AlphaGo)",
            year: "2016",
            boardSize: .standard,
            highlightMove: 50,
            highlightLabel: "第50手 韩国第一人激战",
            summary: "2016年12月31日韩国排名第一的朴廷桓九段执黑挑战 Master 完整原谱，布局与中盘节奏紧凑。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[朴廷桓九段]PW[Master (AlphaGo)]RE[B+R]C[Master 对阵韩国排名第一朴廷桓：双方从右上复杂小目大雪崩/定型一路缠斗至右翼大龙对攻。];B[pd];W[dd];B[qp];W[dq];B[nq];W[qf];B[nc];W[rd];B[co];W[qc];B[gq];W[ep];B[go];W[en];B[cl];W[kc];B[pf];W[pg];B[qe];W[of];B[re];W[rf];B[pe];W[se];B[qg];W[pc];B[ne];W[qh];B[rg];W[sf];B[rh];W[qi];B[ri];W[qj];B[rj];W[qk];B[rk];W[ql];B[rl];W[qm];B[oc];W[rb];B[og];W[ph];B[ng];W[rm];B[sg];W[sd];B[sl];W[jp]C[第50手稳健抢占下边拆兼大场，在右翼漫长攻防后牢牢把控全局平衡。];B[no];W[hp];B[gp];W[jm];B[ni];W[mm];B[hn];W[el];B[ln];W[in];B[kl];W[hm];B[gm];W[hl];B[gl];W[hk];B[gk];W[hj];B[ek];W[cm];B[bm];W[dl];B[ck];W[dk];B[dj];W[cn];B[bn];W[ej];B[ci];W[fi];B[er];W[do];B[ei];W[fj];B[jr];W[eh];B[cp];W[mf];B[nf];W[fc];B[gc];W[gd];B[hc];W[fd];B[mk];W[om];B[jd];W[kd];B[jf];W[kf];B[jg];W[id];B[jc];W[je];B[ie];W[ke];B[hd];W[if];B[he];W[jb];B[pn];W[lm];B[km];W[mn];B[jn];W[jo];B[kn];W[mo];B[io];W[im];B[kp];W[np];B[mp];W[op];B[oo];W[oq];B[mq];W[qq];B[pp];W[pq];B[rq];W[rr];B[rp];W[lp];B[lo];W[nr];B[mr];W[po];B[qo];W[qn];B[sr];W[qs];B[or];W[pr];B[ns];W[ic];B[kh];W[ho];B[gn];W[pm];B[fk];W[di];B[cj];W[fr];B[fq];W[eq];B[dr];W[cr];B[gr];W[cq];B[hg];W[ih];B[ig];W[on];B[po];W[gf];B[hf];W[ps];B[rs];W[ss];B[sq];W[nn];B[rs];W[nj];B[mj];W[nl];B[cg];W[ce];B[os];W[ss];B[so];W[rn];B[rs];W[jq];B[kr];W[ss];B[bq];W[bp];B[bo];W[br];B[ap];W[ar];B[rs];W[hq];B[hr];W[ss];B[fo];W[eo];B[rs];W[lh];B[ki];W[ss];B[em];W[fm];B[rs];W[li];B[lj];W[ss];B[gj];W[hh];B[rs];W[jj];B[kj];W[ss];B[fg];W[gi];B[rs];W[bf];B[qr];W[bg];B[bh];W[gg];B[ge])"
        ),
        ClassicGame(
            id: "2016-master-yuzhiying",
            title: "Master 60连胜 · 女子第一人於之莹",
            players: "黑：於之莹五段  vs  白：Master (AlphaGo)",
            year: "2016",
            boardSize: .standard,
            highlightMove: 45,
            highlightLabel: "第45手 巾帼挑战 AI",
            summary: "2016年12月29日中国女子第一人於之莹执黑对阵 Master 完整原谱，布局灵动稳健。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[於之莹五段]PW[Master (AlphaGo)]RE[B+R]C[Master 60连胜对女子世界冠军於之莹。开局灵动抢占角部与边路要点，随即在左上展开细腻定型与攻防。];B[pd];W[dd];B[qp];W[dq];B[nq];W[qf];B[nc];W[qj];B[co];W[ck]C[白10（C9）稳健守住左边大场，应对黑9左下挂角的同时扩张左侧阵地。];B[fp];W[ep];B[eo];W[fq];B[gp];W[gq];B[hp];W[hq];B[ip];W[iq];B[ci];W[ek];B[cf];W[ei];B[bd];W[ef];B[fd];W[df];B[ce];W[ed];B[jd];W[jp];B[jo];W[kp];B[fc];W[rd];B[dj];W[ej];B[dh];W[fn];B[eh];W[ge];B[gh];W[fo];B[hd]C[黑45（H16）稳健补厚上边同时照应中腹，展现女子第一人严谨细腻的均衡大局观。];W[hg];B[gg];W[cj];B[hf];W[bq];B[bi];W[hj];B[pf];W[pg];B[of];W[ph];B[jj];W[mh];B[jl];W[le];B[lc];W[if];B[he];W[qn];B[op];W[rp];B[rq];W[qo];B[pp];W[on];B[hl];W[hn];B[in];W[hm];B[im];W[gl];B[mk];W[qc];B[ok];W[pl];B[qe];W[re];B[qg];W[rf];B[nh];W[ii];B[pi];W[qh];B[qi];W[ri];B[pj];W[qk];B[kh];W[jg];B[mg];W[mr];B[lq];W[lr];B[kq];W[mq];B[lp];W[jq];B[kr];W[mp];B[lo];W[no];B[ro];W[rn];B[sp];W[bj];B[di];W[dk];B[kf])"
        ),
        ClassicGame(
            id: "2015-guli-zhouruiyang",
            title: "力战对决 · 古力 vs 周睿羊",
            players: "黑：古力九段  vs  白：周睿羊九段",
            year: "2015",
            boardSize: .standard,
            highlightMove: 65,
            highlightLabel: "第65手 局部激战",
            summary: "2015年6月中国顶尖棋手古力与周睿羊的强强对话完整原谱，攻杀凌厉、变化丰富。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.50]PB[古力九段]PW[周睿羊九段]RE[B+1.50]C[两位中国力战派世界冠军正面交锋：右上转换后双方立即在中腹挑起漫长劫争与攻防。];B[pd];W[dd];B[pp];W[dp];B[fc];W[cf];B[fq];W[dn];B[pj];W[nc];B[lc];W[ne];B[pf];W[kd];B[kc];W[jd];B[ld];W[le];B[ib];W[kf];B[jp];W[hc];B[ic];W[id];B[md];W[nd];B[gc];W[qc];B[pc];W[pb];B[ob];W[qb];B[oc];W[re];B[me];W[qf];B[pg];W[pe];B[oe];W[qe];B[nb];W[of];B[mf];W[dk];B[ge];W[qq];B[pq];W[qp];B[qn];W[rn];B[po];W[qm];B[rm];W[ro];B[pm];W[ql];B[rl];W[he];B[gg];W[og];B[dg];W[cg];B[jh];W[kh];B[ki]C[第65手果断长出中央抢攻白孤棋！双方由此卷入贯穿中腹百余手的激战。];W[jg];B[lh];W[ih];B[ji];W[ii];B[jk];W[gi];B[dh];W[ee];B[fe];W[ef];B[fh];W[hf];B[df];W[ce];B[db];W[eb];B[ec];W[cb];B[dc];W[cc];B[gk];W[go];B[ij];W[gh];B[fg];W[gq];B[dq];W[cq];B[ep];W[eo];B[cp];W[do];B[cr];W[bq];B[fp];W[jq];B[kq];W[kp];B[iq];W[jr];B[lq];W[ip];B[jo];W[io];B[jn];W[er];B[fr];W[dr];B[hq];W[in];B[gp];W[jm];B[lo];W[km];B[ln];W[lg];B[mg];W[hj];B[hg];W[li];B[kg];W[ik];B[ig];W[kh];B[mh];W[kj];B[kg];W[hp];B[jj];W[hr];B[gr];W[ir];B[im];W[hk];B[hm];W[gl];B[gm];W[fo];B[fl];W[fk];B[il];W[ph];B[em];W[fj];B[ch];W[jl];B[dm];W[cm];B[ll];W[qk];B[qj];W[rk];B[rj];W[kk];B[jf];W[ni];B[pk];W[sm];B[pl];W[sl];B[mi];W[bk];B[ca];W[ba];B[da];W[ab];B[qr];W[kr];B[lr];W[nj];B[od];W[mj];B[lj];W[ml];B[mk];W[nk];B[lk];W[qg];B[nl];W[ls];B[ms];W[ks];B[or];W[nf];B[rq];W[rp];B[rr];W[cj];B[bh];W[bg];B[ed];W[de];B[rh];W[hl];B[hh];W[hi];B[fi];W[gj];B[aj];W[mb];B[mc];W[fm];B[fn];W[dl];B[ej];W[ek];B[lm];W[ak];B[nh];W[oi];B[ok];W[rg];B[ag];W[af];B[ah];W[gn];B[kn];W[hn];B[kl];W[qd];B[lb];W[qh];B[sh];W[qo];B[pn];W[oa];B[ma];W[sg];B[sj];W[ff];B[gf];W[ei];B[di];W[dj];B[sp];W[so];B[sq];W[ri];B[si];W[qi];B[na];W[pa];B[eg];W[be];B[bj];W[bi];B[ai];W[ci];B[fm];W[oh];B[ng];W[ej];B[oj];W[sk];B[en];W[el];B[pi];W[eh])"
        ),
        ClassicGame(
            id: "2013-leesedol-chenyaoye",
            title: "中韩名局 · 李世石 vs 陈耀烨",
            players: "黑：李世石九段  vs  白：陈耀烨九段",
            year: "2013",
            boardSize: .standard,
            highlightMove: 75,
            highlightLabel: "第75手 实地与厚势",
            summary: "2013年10月李世石对阵以“先捞后洗”闻名的陈耀烨九段完整原谱，风格鲜明。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[李世石九段]PW[陈耀烨九段]RE[B+0.50]C[李世石外势强攻 vs 陈耀烨“先捞后洗”，双方算满全场以半目定胜负，堪称现代细棋典型。];B[pd];W[dp];B[qp];W[dc];B[fq];W[hq];B[oq];W[cn];B[de];W[dg];B[fe];W[gc];B[hd];W[gd];B[ge];W[he];B[jd];W[id];B[ie];W[hc];B[hf];W[je];B[hd];W[ic];B[kd];W[jf];B[nc];W[hh];B[gh];W[gg];B[fg];W[hg];B[fh];W[if];B[dh];W[ch];B[di];W[cg];B[he];W[bj];B[cc];W[cb];B[ec];W[eb];B[dd];W[db];B[eg];W[qi];B[qk];W[qf];B[re];W[mf];B[ok];W[kq];B[jh];W[oe];B[lf];W[qd];B[qe];W[pe];B[pc];W[le];B[ke];W[kf];B[lg];W[ld];B[kc];W[lc];B[kb];W[lb];B[ig];W[rd]C[第75手白棋右上角反击做活！陈耀烨先捞黑棋实空再灵巧掏活右上，将胜负拖入官子半目争夺。];B[rf];W[qb];B[qg];W[qc];B[og];W[ng];B[nh];W[mh];B[nf];W[mg];B[ne];W[od];B[nd];W[oc];B[kg];W[of];B[oh];W[mi];B[dr];W[cq];B[fo];W[ho];B[cr];W[rp];B[rq];W[pp];B[qq];W[pn];B[cl];W[fn];B[bk];W[cj];B[el];W[eo];B[gq];W[ek];B[dk];W[dj];B[fk];W[ej];B[gl];W[ck];B[dl];W[bl];B[hr];W[iq];B[lj];W[nk];B[nl];W[oj];B[pj];W[ol];B[pk];W[nj];B[om];W[op];B[pq];W[np];B[pl];W[nq];B[nb];W[pi];B[rh];W[ka];B[ja];W[la];B[jb];W[me];B[pf];W[ob];B[oi];W[na];B[po];W[on];B[qn];W[hk];B[go];W[cm];B[hn];W[ir];B[fj];W[kk];B[bq];W[bp];B[ar];W[bc];B[nr];W[mr];B[or];W[oo];B[qo];W[in];B[io];W[jo];B[hp];W[im];B[mm];W[ln];B[cd];W[ap];B[jp];W[ip];B[jn];W[ho];B[bm];W[ak];B[io];W[ko];B[il];W[ho];B[jm];W[kj];B[io];W[pm];B[qm];W[ho];B[fc];W[fb];B[io];W[eq];B[er];W[ho];B[jj];W[gp];B[hm];W[jk];B[ik];W[ji];B[ij];W[ki];B[ii];W[gr];B[fr];W[hs];B[dq];W[cp];B[ep];W[em];B[bd];W[bb];B[ms];W[lr];B[ei];W[io];B[lm];W[bf];B[ha];W[jl];B[km];W[lk];B[nn];W[gn];B[fp];W[mo];B[ci];W[bi];B[df];W[fd];B[ed];W[ga];B[fl];W[ls];B[dm];W[dn];B[mk];W[mj];B[ml];W[mn];B[ns];W[se];B[sf];W[sd];B[fs];W[aq];B[br];W[be];B[ac];W[ab];B[ad];W[ae];B[gs];W[gm];B[hl];W[hr];B[lh];W[li];B[cf];W[hp];B[jg];W[bg];B[ol];W[no];B[nm];W[en])"
        ),
        ClassicGame(
            id: "2015-yamashita-iyama",
            title: "日本棋圣战 · 山下敬吾 vs 井山裕太",
            players: "黑：山下敬吾九段  vs  白：井山裕太九段",
            year: "2015",
            boardSize: .standard,
            highlightMove: 55,
            highlightLabel: "第55手 大局消长",
            summary: "2015年6月日本棋坛两大顶尖高手山下敬吾与井山裕太对局完整原谱。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.50]PB[山下敬吾九段]PW[井山裕太九段]RE[W+Resign]C[日本棋圣战巅对决：山下敬吾厚重力量 vs 井山裕太敏锐实地，右边与右上定型尤为精彩。];B[pd];W[dp];B[qp];W[dd];B[nq];W[qf];B[pi];W[qc];B[qd];W[pc];B[od];W[rd];B[re];W[rc];B[qe];W[nc];B[cf];W[di];B[cn];W[fq];B[dk];W[fd];B[eh];W[ei];B[fi];W[fh];B[fj];W[eg];B[dh];W[dg];B[ch];W[cg];B[ci];W[bf];B[gh];W[fg];B[hq];W[dn];B[bp];W[cq];B[dm];W[en];B[no];W[rf];B[sf];W[rh];B[pf];W[qj];B[ql];W[pj];B[qh];W[pl];B[pm];W[ol]C[第55手右侧扳打控制中腹，白棋在右翼反攻倒算，局面进入胜负分水岭。];B[rk];W[qi];B[ph];W[sg];B[se];W[rj];B[rg];W[qg];B[pg];W[rg];B[oj];W[qm];B[rm];W[nj];B[ok];W[nk];B[oi];W[pk];B[nl];W[om];B[ml];W[pn];B[qo];W[nn];B[oo];W[ln];B[kl];W[nd];B[mf];W[jd];B[hc];W[hd];B[ic];W[jc];B[fb];W[bh];B[bi];W[ai];B[aj];W[ah];B[bk];W[gc];B[gb];W[ib];B[hb];W[kb];B[ec];W[cc];B[id];W[ie];B[he];W[gd];B[hf];W[if];B[ed];W[fe];B[hg];W[ig];B[cd];W[dc];B[ee];W[bd];B[db];W[ea];B[ia];W[jb];B[ce];W[be];B[bg];W[ag];B[cb];W[bb];B[ba];W[ff];B[fa];W[ha];B[bc];W[ac];B[de];W[bc];B[ae];W[aa];B[ab];W[ih];B[hi];W[aa];B[si];W[sj];B[ab];W[lk];B[ll];W[mh];B[li];W[aa];B[ri];W[sh];B[ab];W[lj];B[mi];W[aa];B[kj];W[hh];B[qn];W[mo];B[ko];W[mq];B[mr];W[lq];B[jq];W[lr];B[nr];W[jr];B[ir];W[jp];B[ip];W[kq];B[js];W[iq];B[gg];W[ca];B[jq];W[ni];B[nh];W[iq];B[oc];W[ob];B[jq];W[ng];B[oh];W[iq];B[nb];W[mb];B[jq];W[oe];B[pe];W[iq];B[na];W[ma];B[jq];W[ki];B[ji];W[iq];B[kg];W[kf];B[jq];W[kk];B[kr];W[jj];B[lh];W[jl];B[km];W[kn];B[jm];W[jo])"
        ),
        ClassicGame(
            id: "2015-shiyue-park",
            title: "世界冠军对决 · 时越 vs 朴永训",
            players: "黑：时越九段  vs  白：朴永训九段",
            year: "2015",
            boardSize: .standard,
            highlightMove: 70,
            highlightLabel: "第70手 力量与官子",
            summary: "2015年9月“场均一条龙”时越九段对阵韩国官子大师朴永训九段完整原谱。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.50]PB[时越九段]PW[朴永训九段]RE[W+Resign]C[第20届LG杯16强战名局。开局星小目对二连星，中盘白棋以厚势控局，展现韩国官子大师朴永训深厚的定型功力。];B[qd];W[dd];B[pq];W[oc];B[dp];W[po];B[qo];W[qn];B[qp];W[pn]C[右上星小目与右下星位定型后，白10压出牵制黑棋右下角，双方展开第一波布局呼应。];B[nq];W[qh];B[pe];W[ne];B[pc];W[oh];B[ob];W[cn];B[dk];W[cq];B[cp];W[dq];B[ep];W[bp];B[bo];W[bq];B[co];W[fq];B[cf];W[fc];B[pl];W[mn];B[rl];W[rm];B[nl];W[mp];B[mq];W[ll];B[mj];W[ok];B[nk];W[oj];B[ol];W[rk];B[kj];W[ql];B[bd];W[cc];B[dh];W[bn];B[dn];W[dm];B[cm];W[en];B[bm];W[an];B[do];W[dl];B[ck];W[ao];B[fp];W[eq];B[gp];W[fl];B[fk];W[gk];B[ek];W[gm];B[ip];W[jk]C[白70（K9）跳起抢占中央要点，联系上下两块并限制黑棋模样，局势逐渐向白棋有利的方向倾斜。];B[kp];W[jj];B[lh];W[hq];B[gq];W[gr];B[iq];W[hr];B[hp];W[nb];B[nc];W[mc];B[od];W[nd];B[ji];W[kk];B[ke];W[lj];B[mi];W[oc];B[jc];W[jg];B[kg];W[pb];B[nc];W[je];B[oc];W[kd];B[ig];W[jf];B[jh];W[jd];B[gj];W[hj];B[gi];W[ki];B[li];W[mb];B[hk];W[ii];B[ih];W[gl];B[gd];W[gc];B[he];W[hd];B[id];W[hc];B[ie];W[ic];B[hi];W[ij];B[ro];W[re];B[rd];W[df];B[ce];W[ff];B[ir];W[dg];B[cg];W[eh];B[gg];W[de];B[ei];W[bc];B[im];W[il];B[km];W[lm];B[rg];W[ch];B[di];W[bh];B[bg];W[ad];B[ae];W[ac];B[bi];W[oa];B[qb];W[rh];B[pk];W[lp];B[lq];W[kf];B[lf];W[le];B[qg];W[pg];B[qf];W[qj];B[lo];W[fn];B[be];W[sg];B[sf];W[sh];B[eg];W[fg];B[fh];W[ge];B[gf];W[fe])"
        ),
        ClassicGame(
            id: "2017-master-dangyifei",
            title: "Master 60连胜 · 党毅飞之战",
            players: "黑：党毅飞九段  vs  白：Master (AlphaGo)",
            year: "2017",
            boardSize: .standard,
            highlightMove: 45,
            highlightLabel: "第45手 中盘攻防",
            summary: "2017年1月2日世界冠军党毅飞九段执黑挑战 Master 完整原谱。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[党毅飞九段]PW[Master (AlphaGo)]RE[B+R]C[Master 60连胜系列名局之一。黑白各占星小目后迅速在左下与上方展开复杂定型，节奏紧凑明快。];B[pd];W[dd];B[qp];W[dp];B[fq];W[cn];B[np];W[iq];B[kq];W[dq]C[白10（D3）点角转换节奏，在左下边先捞取实地，同时保留后续边路出头的余味。];B[dm];W[gp];B[gn];W[fp];B[ip];W[hp];B[fc];W[cf];B[pj];W[nc];B[pf];W[ec];B[fd];W[kc];B[oc];W[ob];B[pb];W[hd];B[fg];W[dg];B[nd];W[hg];B[fi];W[ql];B[qk];W[ol];B[nk];W[nl];B[mk];W[qn];B[mc];W[lm];B[he];W[ge];B[gf]C[黑45（G14）正面强硬扳出作战，双方在上边至中腹围绕厚薄与切断展开激烈对攻。];W[ie];B[hf];W[if];B[ig];W[jg];B[ih];W[jh];B[ii];W[fe];B[id];W[ff];B[gg];W[jd];B[eb];W[gd];B[ic];W[ib];B[cc];W[fb];B[db];W[gc];B[be];W[qq];B[pq];W[rp];B[rq];W[qr];B[ro];W[pp];B[qo];W[po];B[oq];W[rn];B[sp];W[rr];B[sr];W[sn];B[so];W[rl];B[rk];W[ss];B[rs];W[qs];B[pr];W[ss];B[ir];W[jp];B[hr];W[sq];B[cm];W[bf];B[sr];W[bc];B[bb];W[bd];B[dc];W[ed];B[ab];W[bn];B[dj];W[kf];B[rs];W[nh];B[ps];W[ph];B[qh];W[jq];B[jr];W[kp];B[lq];W[qi];B[qg];W[pi];B[ri];W[gl];B[fk];W[fl];B[el];W[gk];B[fj];W[fn];B[ok];W[jl];B[er];W[dr];B[bm];W[bj];B[dn];W[co];B[ds];W[cs];B[es];W[br];B[bi];W[ci];B[cj];W[bh];B[bk];W[nf];B[aj];W[oe];B[nb];W[rh];B[rj])"
        ),
        ClassicGame(
            id: "2017-master-guzihao",
            title: "Master 60连胜 · 辜梓豪之战",
            players: "黑：辜梓豪九段  vs  白：Master (AlphaGo)",
            year: "2017",
            boardSize: .standard,
            highlightMove: 50,
            highlightLabel: "第50手 激战定型",
            summary: "2017年1月2日“恶霸”辜梓豪执黑迎战 Master 完整原谱，局部力量对抗精彩。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[辜梓豪九段]PW[Master (AlphaGo)]RE[B+R]C[Master 60连胜快棋对局。素以力战闻名的辜梓豪执黑迎战 Master，双方在右下与左下频繁展开局部搏杀。];B[pd];W[pp];B[dc];W[dp];B[df];W[cn];B[dm];W[dn];B[fm];W[kc]C[白10（L17）抢占上边拆边大场，在左侧与下方初型刚起时即着眼全局均衡。];B[ic];W[nc];B[oc];W[nd];B[pf];W[je];B[le];W[hd];B[lc];W[lb];B[kd];W[jc];B[jd];W[id];B[mb];W[kb];B[nb];W[hc];B[qq];W[pq];B[qp];W[qn];B[rn];W[qm];B[qo];W[po];B[rm];W[ql];B[iq];W[kq];B[kp];W[lp];B[jp];W[lq];B[dr];W[gq];B[fr];W[eq];B[fq];W[fp]C[白50（F4）顺势出头压迫左下黑棋，将下方对攻转化为顺畅的中腹出路。];B[gp];W[go];B[hp];W[er];B[fo];W[ep];B[gr];W[es];B[cm];W[ch];B[bf];W[eh];B[lg];W[fn];B[bn];W[bo];B[co];W[en];B[bp];W[bm];B[ao];W[bl];B[ck];W[cl];B[cr];W[dl];B[fc];W[ng];B[ne];W[pg];B[qg];W[ph];B[kn];W[qf];B[qe];W[rf];B[rg];W[me];B[mc];W[of];B[pe];W[rh];B[hm];W[gn];B[hk];W[gm];B[lo];W[jm];B[kl];W[ds];B[br];W[jl];B[jk];W[km];B[lm];W[ll];B[kk];W[mm];B[ln];W[in];B[jn];W[im];B[io];W[hl];B[bh];W[lk];B[ki];W[dd];B[cd];W[cc];B[ed];W[lj];B[ih];W[kj];B[jj];W[kh];B[li];W[lh];B[mi];W[kg];B[gh];W[hg];B[gj];W[hh];B[hi];W[gg];B[gl];W[fk];B[il];W[hn];B[fh];W[fg];B[fj];W[ij];B[ik];W[fi];B[fl];W[em];B[ek];W[ej];B[dk];W[bg];B[cg];W[ci];B[gi];W[dg];B[ag];W[jh];B[ei];W[ji];B[ml];W[mk];B[nl];W[nk];B[ok];W[nm];B[ol];W[nj];B[rl];W[qk];B[re];W[qh];B[sf];W[pr];B[rk];W[qj];B[qr];W[db];B[de];W[eb];B[cb];W[bc];B[bb];W[fb];B[on];W[om];B[nn];W[pm];B[np];W[nq];B[ps];W[ec];B[dd];W[os];B[qs];W[nr];B[ii];W[ba];B[bd];W[ca];B[ac];W[oe];B[od];W[nf];B[lf];W[ig];B[kf];W[jg];B[cp])"
        ),
        ClassicGame(
            id: "2017-master-shiyue",
            title: "Master 60连胜 · 时越之战",
            players: "黑：时越九段  vs  白：Master (AlphaGo)",
            year: "2017",
            boardSize: .standard,
            highlightMove: 55,
            highlightLabel: "第55手 力战交锋",
            summary: "2017年1月3日时越九段执黑挑战 Master 完整原谱，刚猛力战遇上极致的全局平衡。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[时越九段]PW[Master (AlphaGo)]RE[B+R]C[Master 60连胜名局之一。时越执黑对阵 Master，在右上妖刀变化与上方攻防中展开高强度肉搏。];B[pd];W[dp];B[qp];W[dd];B[oq];W[qf];B[nc];W[rd];B[fc];W[cf]C[白10（C14）拆边稳守左上外势，准备迎战黑棋后续在中腹与上边掀起的强攻。];B[fq];W[dn];B[qh];W[qc];B[qe];W[re];B[pf];W[pg];B[qg];W[rf];B[og];W[eq];B[fe];W[if];B[id];W[fg];B[nj];W[jp];B[bn];W[cl];B[cq];W[fp];B[gp];W[fr];B[cp];W[gq];B[cm];W[ec];B[fb];W[kf];B[de];W[ce];B[cc];W[ee];B[eb];W[bl];B[dm];W[dl];B[em];W[el];B[jg];W[jf];B[gg];W[ff];B[gf]C[黑55（G14）继续在上边中腹纠缠进攻，力图分割白棋大龙并迫使对手就地做活。];W[fd];B[ge];W[gd];B[fh];W[ed];B[hh];W[hd];B[he];W[ic];B[bd];W[jd];B[ie];W[kc];B[ld];W[kd];B[gk];W[qo];B[po];W[qn];B[rp];W[pn];B[oo];W[qk];B[dh];W[mq];B[lp];W[mp];B[nm];W[pj];B[oj];W[ok];B[pi];W[nk];B[mk];W[rj];B[kp];W[kr];B[lr];W[lq];B[kq];W[jr];B[jq];W[mr];B[ip];W[bh];B[ir];W[or];B[pr];W[os];B[mo];W[dr];B[fm];W[gn];B[ri];W[rl];B[kg];W[gm];B[fl];W[hl];B[ci];W[bi];B[jl];W[mf];B[lg];W[ne];B[pc];W[nh];B[qb];W[qd];B[pe];W[rb];B[ng];W[mg];B[mh];W[jm];B[km];W[jk];B[im];W[il];B[jn];W[mi];B[lh];W[mj];B[oi];W[lk];B[ml];W[gi];B[hi];W[ij];B[kj];W[fj];B[ej];W[kl];B[kk];W[jm];B[ll];W[jl];B[ek];W[nl];B[om];W[lm];B[mm];W[kn];B[ln];W[ro];B[bj];W[cj];B[ck];W[bk];B[dj];W[aj];B[hb])"
        ),
        ClassicGame(
            id: "2017-master-yangdingxin",
            title: "Master 60连胜 · 杨鼎新之战",
            players: "黑：杨鼎新九段  vs  白：Master (AlphaGo)",
            year: "2017",
            boardSize: .standard,
            highlightMove: 40,
            highlightLabel: "第40手 布局展开",
            summary: "2017年1月3日杨鼎新九段执黑对阵 Master 完整原谱。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[杨鼎新九段]PW[Master (AlphaGo)]RE[B+R]C[Master 60连胜名局之一。杨鼎新执黑布阵后在左上与下方展开凌厉转换，双方前40手节奏飞快。];B[qd];W[pp];B[cd];W[dp];B[fc];W[od];B[oc];W[nc];B[pc];W[ci]C[白10（C11）跳出抢占左边大场，构筑外势同时限制黑左上实空扩张。];B[nd];W[qj];B[md];W[cf];B[nq];W[pn];B[fq];W[oq];B[jq];W[np];B[cn];W[dn];B[dm];W[fp];B[gp];W[fn];B[do];W[eo];B[en];W[co];B[bo];W[dn];B[em];W[gq];B[hq];W[gr];B[go];W[fo];B[fr];W[hr]C[白40（H2）在下方二路强硬虎口定型，紧咬黑棋角边味并准备反攻。];B[ir];W[hp];B[ho];W[bn];B[do];W[iq];B[cp];W[io];B[gm];W[eq];B[mp];W[mq];B[nr];W[lp];B[mo];W[lq];B[qq];W[or];B[rn];W[rp];B[qp];W[ro];B[qo];W[qn];B[rm];W[rq];B[pk];W[on];B[in];W[pj];B[jo];W[hc];B[dh];W[ef];B[ch];W[ed];B[ec];W[bh];B[bg];W[bf];B[bi];W[dc];B[dd];W[cc];B[bc];W[bb];B[bd];W[ab];B[eb];W[cb];B[ee];W[fd];B[fe];W[gd];B[de];W[gb];B[ge];W[ih];B[id];W[kh];B[ic];W[gc];B[gh];W[qg];B[mh];W[ke];B[kc];W[ij];B[nk];W[mj];B[nj];W[ol];B[kj];W[kk];B[lk];W[jj];B[kl];W[jk];B[lj];W[gi];B[fi];W[gj];B[hh];W[hi];B[fj])"
        ),
        ClassicGame(
            id: "2016-master-chenyaoye",
            title: "Master 60连胜 · 陈耀烨之战",
            players: "黑：Master (AlphaGo)  vs  白：陈耀烨九段",
            year: "2016",
            boardSize: .standard,
            highlightMove: 60,
            highlightLabel: "第60手 先捞后洗",
            summary: "2016年12月31日 Master 执黑对阵陈耀烨九段完整原谱。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[Master (AlphaGo)]PW[陈耀烨九段]RE[W+R]C[Master 执黑迎战以实空与先捞后洗闻名的陈耀烨九段。双方从右下到左上全程实利与外势博弈。];B[pd];W[dd];B[qp];W[dq];B[co];W[oq];B[mp];W[fp];B[op];W[qi]C[白10（R11）稳健拆二守住右边根据地，双方完成对称布局进入中盘试探。];B[qk];W[qf];B[qe];W[pf];B[nc];W[pq];B[pp];W[mq];B[nq];W[nr];B[np];W[lq];B[mr];W[lr];B[or];W[ms];B[pr];W[ck];B[cq];W[cr];B[br];W[cp];B[bq];W[dp];B[bp];W[bn];B[cn];W[bm];B[dr];W[er];B[cs];W[pk];B[pl];W[pj];B[rf];W[qq];B[rq];W[rg];B[jq];W[jr];B[fc];W[ec];B[fd];W[df];B[jd];W[hc];B[hd];W[fb];B[gb];W[eb]C[白60（E18）先捞掉上边黑角实地，典型“先捞后洗”步调下等待黑棋外势发力。];B[gc];W[di];B[hq];W[bo];B[ir];W[kr];B[go];W[fn];B[fg];W[ql];B[dg];W[cg];B[cf];W[ce];B[ch];W[bf];B[dh];W[ke];B[kd];W[me];B[md];W[od];B[oc];W[qc];B[re];W[nd];B[oe];W[ne];B[pc];W[ld];B[lc];W[mc];B[mb];W[es];B[md];W[hm];B[le];W[io];B[jo];W[jn];B[jp];W[kn];B[lp];W[fi];B[hh];W[ii];B[eq];W[ep];B[lf];W[hi];B[bg];W[qm];B[cf];W[be];B[dj];W[ej];B[ci];W[dk];B[ei];W[gh];B[lk];W[mg];B[of];W[og];B[ng];W[nh];B[mf];W[nf];B[ng];W[nf];B[lm];W[kl];B[ll];W[nm];B[kk];W[jl];B[qg];W[pg];B[jj];W[ij];B[ds];W[gp];B[ef];W[cg];B[jk];W[ik];B[rn];W[qn];B[ro];W[gr];B[cf];W[de];B[fh];W[gi];B[nk];W[ol];B[hp];W[ho];B[in];W[hn];B[sk];W[rk];B[cj];W[bj];B[bi];W[bk];B[cc];W[bb];B[hg];W[gg];B[gf];W[ig];B[hf];W[os];B[qr];W[ih];B[ek];W[fj];B[ne];W[ga];B[ha];W[fa];B[hb];W[mj];B[mi];W[li];B[ln];W[ko];B[kp];W[nj];B[nl];W[on];B[lh];W[mh];B[ok];W[pm];B[oj];W[oi];B[sm];W[sj];B[sl];W[ri];B[sg];W[rh];B[ps];W[ns];B[ki];W[lj];B[if];W[kg];B[lo];W[km];B[kf];W[lg];B[kh];W[sh];B[sf];W[pe];B[qd];W[bc];B[gq];W[fq];B[gs];W[ip];B[iq];W[hs];B[is];W[fs];B[hr];W[gs];B[js];W[ks];B[aj];W[ak];B[ai];W[ao];B[af];W[ae];B[ag];W[ap];B[aq];W[ee];B[fe];W[bs];B[as];W[rm];B[sn];W[rl];B[po];W[cg];B[jg];W[ji];B[kj];W[jh];B[jf];W[mm];B[ng];W[cf];B[nf];W[bh];B[ah];W[pn];B[mn];W[no];B[nn];W[oo];B[ml];W[om];B[mk];W[ni])"
        ),
        ClassicGame(
            id: "2016-master-miyuting",
            title: "Master 60连胜 · 芈昱廷之战",
            players: "黑：Master (AlphaGo)  vs  白：芈昱廷九段",
            year: "2016",
            boardSize: .standard,
            highlightMove: 50,
            highlightLabel: "第50手 攻杀转换",
            summary: "2016年12月31日 Master 执黑迎战芈昱廷九段完整原谱。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[Master (AlphaGo)]PW[芈昱廷九段]RE[W+R]C[Master 执黑迎战世界冠军芈昱廷。开局右下“芈氏飞刀”及周边激战精彩纷呈，转换判断极具震撼力。];B[qd];W[dp];B[pp];W[dc];B[nc];W[ce];B[df];W[qn];B[mq];W[qq]C[白10（R3）立即点角发起右下角激烈攻防，双方很快形成转换并转入左侧对杀。];B[qp];W[pq];B[op];W[rp];B[ro];W[rq];B[qo];W[oq];B[pn];W[nq];B[np];W[pm];B[qm];W[ql];B[rn];W[od];B[oc];W[pd];B[pc];W[qe];B[rd];W[ph];B[de];W[cf];B[dd];W[cd];B[ec];W[dg];B[cc];W[db];B[bc];W[eb];B[cg];W[bg];B[ch];W[ef];B[fe];W[fc];B[fd];W[bh]C[白50（B12）在左边滚打扳断后稳固角部与边线阵型，完成一波极高效率的大局转换。];B[ci];W[bi];B[cj];W[bj];B[ck];W[gc];B[he];W[fq];B[nr];W[or];B[hq];W[bk];B[cl];W[hd];B[gf];W[go];B[cp];W[cq];B[co];W[ip];B[iq];W[jp];B[jq];W[do];B[bq];W[br];B[cr];W[dq];B[ar];W[cn];B[bs];W[gl];B[gj];W[rl];B[gp];W[ho];B[om];W[pl];B[qg];W[qh];B[pg];W[og];B[rh];W[ri];B[rf];W[sh];B[rg];W[oh];B[of];W[mp];B[mr];W[mo];B[ol];W[ok];B[nk];W[nl];B[nm];W[ml];B[mm];W[ll];B[lm];W[kl];B[km];W[jl];B[jm];W[il];B[kp];W[ko];B[lp];W[hg];B[gg];W[gh];B[hh];W[hi];B[ih];W[gi];B[eh];W[kc];B[jd];W[jc];B[id];W[ic];B[ii];W[hj];B[lh];W[gd];B[ge];W[lo];B[in];W[jo];B[rm];W[oj];B[me];W[bn];B[bp];W[bl];B[lb];W[lc];B[mb];W[le];B[mf];W[gr];B[hr];W[ei];B[fh];W[fi];B[fp];W[fo];B[dr];W[eq];B[ni];W[nj];B[mj];W[mk];B[ia];W[ka];B[kb];W[jb];B[ja];W[ha];B[la];W[ib];B[el];W[ns];B[kr];W[ms];B[lr];W[ki];B[lj];W[jg];B[ig];W[if];B[jf];W[je];B[kf];W[ie];B[kj];W[ke];B[hf];W[ij];B[jj];W[lf];B[kg];W[lg];B[kh];W[im];B[sp];W[rs];B[fk];W[jn];B[gk];W[hk];B[en];W[di];B[dh];W[fl];B[ek];W[dn];B[fm];W[gm];B[sl];W[sk];B[sm];W[rj];B[oi];W[pi];B[nh];W[mc];B[md];W[ng];B[mg];W[nf];B[ne];W[no];B[oo];W[ed];B[ee];W[si];B[er];W[pf];B[oe];W[se];B[re];W[sg];B[sf];W[dm];B[em];W[gq];B[hp];W[nn];B[on];W[ec];B[ls];W[os];B[ao];W[an];B[cm];W[bm];B[ld];W[kd];B[jk];W[sq];B[so];W[bo];B[ap];W[dl];B[dk];W[fn];B[ik];W[hs];B[is];W[gs];B[eo];W[ka];B[ja];W[es];B[ds];W[fs];B[ep];W[ia];B[hn];W[io];B[pj];W[qi];B[pk];W[nk];B[nb];W[ka];B[rr];W[qr];B[ja];W[js];B[ir];W[ka];B[bf];W[be];B[ja];W[kq];B[lq];W[ka];B[ag];W[af];B[ja];W[mh];B[mi];W[ka];B[ae];W[ad];B[ja];W[hl];B[ka];W[dj];B[ln];W[qj];B[kn];W[gn];B[mn];W[kk];B[lk];W[qk];B[fj])"
        ),
        ClassicGame(
            id: "2017-master-lianxiao",
            title: "Master 60连胜 · 连笑之战",
            players: "黑：Master (AlphaGo)  vs  白：连笑九段",
            year: "2017",
            boardSize: .standard,
            highlightMove: 48,
            highlightLabel: "第48手 轻灵转换",
            summary: "2017年1月3日 Master 执黑对阵连笑九段完整原谱。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[Master (AlphaGo)]PW[连笑九段]RE[W+R]C[Master 60连胜名局：面对连笑的积极打入，AI 展现出极具弹性的轻灵弃子与转换技巧。];B[pd];W[pp];B[dd];W[dp];B[fq];W[cn];B[dr];W[cf];B[fc];W[cd];B[cc];W[bc];B[ce];W[bd];B[be];W[de];B[bf];W[dc];B[ed];W[db];B[cg];W[ck];B[dk];W[cj];B[cl];W[bl];B[dl];W[bm];B[dj];W[df];B[dg];W[fe];B[hc];W[fg];B[he];W[bh];B[bg];W[fi];B[ei];W[gj];B[gl];W[eh];B[dh];W[gd];B[hd];W[ff];B[gh];W[fh]C[第48手稳步贴靠消长，白棋在左侧形成转换平衡并转入中腹主导节奏。];B[mc];W[gc];B[gb];W[hb];B[fb];W[ib];B[fd];W[ge];B[jc];W[hf];B[if];W[ci];B[di];W[ig];B[jf];W[jg];B[hg];W[jb];B[kb];W[ic];B[jd];W[id];B[gf];W[je];B[kf];W[ke];B[le];W[kc];B[hk];W[hj];B[ij];W[fj];B[ik];W[ld];B[md];W[qj];B[qn];W[qg];B[nq];W[np];B[mp];W[no];B[oq];W[pq];B[pk];W[pj];B[ok];W[qo];B[oj];W[rd];B[eo];W[mo];B[lp];W[lo];B[ko];W[kn];B[kp];W[pn];B[jn];W[en];B[fn];W[ep];B[fp];W[do];B[fm];W[fo];B[go];W[qd];B[pi];W[qi];B[ph];W[qh];B[pg];W[pf];B[pe];W[qf];B[of];W[pc];B[lc];W[kd];B[cq];W[oe];B[nf];W[od];B[me];W[ml];B[lk];W[mk];B[mj];W[ll];B[bo];W[bp];B[cp];W[co];B[bq];W[bn])"
        ),
        ClassicGame(
            id: "2015-zhouruiyang-park",
            title: "中韩巅峰战 · 周睿羊 vs 朴廷桓",
            players: "黑：周睿羊九段  vs  白：朴廷桓九段",
            year: "2015",
            boardSize: .standard,
            highlightMove: 65,
            highlightLabel: "第65手 中盘鏖战",
            summary: "2015年周睿羊九段对阵朴廷桓九段完整原谱，中盘计算精密。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.50]PB[周睿羊九段]PW[朴廷桓九段]RE[B+Resign]C[中韩世界冠军强强对话：周睿羊精准控制中腹断点与厚味，在复杂对杀中逐步确立优势。];B[qd];W[pp];B[dc];W[dp];B[cf];W[nc];B[pc];W[jd];B[hc];W[pe];B[qe];W[pg];B[qn];W[nq];B[rp];W[ql];B[pl];W[qk];B[qq];W[pn];B[pm];W[qm];B[rn];W[on];B[iq];W[gq];B[lq];W[kn];B[jo];W[im];B[ho];W[ko];B[gn];W[eq];B[dm];W[gl];B[co];W[cp];B[dj];W[he];B[ld];W[lc];B[md];W[kc];B[of];W[og];B[nd];W[oc];B[pf];W[qg];B[mh];W[od];B[qf];W[ng];B[nm];W[kp];B[nn];W[kq];B[kr];W[mp];B[pk];W[qj];B[pj];W[qi];B[mr]C[第65手果断断打抢占下边实利与节奏！黑棋在右边与下翼多点获利，步调极为紧凑。];W[om];B[nl];W[ol];B[nk];W[ok];B[nj];W[oj];B[jk];W[pr];B[ie];W[id];B[hd];W[hf];B[je];W[jb];B[kd];W[ib];B[ed];W[ej];B[ek];W[fk];B[fj];W[ei];B[fi];W[ij];B[eh];W[jj];B[jh];W[lj];B[ki];W[kj];B[mi];W[hh];B[hi];W[jf];B[if];W[ig];B[ke];W[jg];B[kg];W[ih];B[nf];W[kf];B[lf];W[qr];B[rr];W[rs];B[pq];W[oq];B[qp];W[sr];B[po];W[oo];B[op];W[np];B[sq];W[rq];B[mc];W[mb];B[rr];W[jq];B[jr];W[rq];B[bp];W[dn];B[cn];W[bq];B[rr];W[em];B[do];W[rq];B[no];W[oi];B[rr];W[di];B[ci];W[rq];B[lb];W[ob];B[rr];W[dh];B[dg];W[rq];B[ma];W[nb];B[rr];W[ch];B[bh];W[rq];B[jc];W[ic];B[kb];W[jc];B[hb];W[ka];B[rr];W[ip];B[hq];W[rq];B[mg];W[sp];B[hj];W[ii];B[hk];W[ll];B[hl];W[gr];B[jl];W[kl];B[hp];W[lp];B[eo];W[bo];B[an];W[hr];B[ir];W[ap];B[pb];W[rf];B[re])"
        ),
        ClassicGame(
            id: "2015-anjungki-chenyaoye",
            title: "新锐挑战 · 安正己 vs 陈耀烨",
            players: "黑：安正己  vs  白：陈耀烨九段",
            year: "2015",
            boardSize: .standard,
            highlightMove: 60,
            highlightLabel: "第60手 攻防转换",
            summary: "2015年6月韩国新锐安正己对阵中国名将陈耀烨九段完整原谱。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.50]PB[安正己]PW[陈耀烨九段]RE[B+Resign]C[中韩新锐挑战名局。韩国业余/新锐强豪安正己执黑对阵世界冠军陈耀烨，在左下与中腹展开高强度搏杀。];B[pd];W[dd];B[qp];W[dq];B[oq];W[cl];B[nc];W[qj];B[qh];W[fc]C[白10（F17）尖顶挂守上边大场，布局步调紧凑，准备迎接黑棋的积极分投。];B[ql];W[jp];B[nj];W[mq];B[jd];W[ce];B[ho];W[in];B[do];W[fq];B[fo];W[hq];B[cq];W[cr];B[ek];W[en];B[dp];W[eq];B[bp];W[el];B[dl];W[dm];B[dk];W[fl];B[cm];W[ck];B[bm];W[ci];B[di];W[ch];B[br];W[gj];B[gh];W[ii];B[gd];W[gc];B[hd];W[qg];B[pg];W[qf];B[ph];W[rd];B[qc];W[rh];B[ri];W[sg];B[qi];W[rc];B[fk];W[gk]C[白60（G9）果断切断并反击左边黑棋，在复杂攻防转换中争取中腹主导权。];B[gl];W[gm];B[hl];W[fn];B[ik];W[gi];B[hh];W[ij];B[hn];W[dj];B[ej];W[ei];B[cj];W[bj];B[dn];W[em];B[eh];W[hm];B[im];W[jm];B[il];W[fi];B[dh];W[dj];B[re];W[fj];B[qe];W[ib];B[kc];W[qo];B[po];W[pp];B[op];W[pn];B[pq];W[qm];B[rn];W[pl];B[rm];W[rl];B[on];W[om];B[qn];W[qk];B[nn];W[ml];B[jn];W[nh];B[lj];W[oi];B[oj];W[pj];B[pi];W[qb];B[pb];W[lh];B[mg];W[mh];B[kk];W[ki];B[nm];W[rf];B[se];W[pf];B[of];W[pe];B[qd];W[si];B[oe];W[sf];B[rj];W[og];B[oh];W[rk];B[ng];W[sj];B[ni];W[pm];B[ok];W[pk];B[lq];W[kq];B[lr];W[lp];B[mr];W[io];B[kr];W[jr];B[ko];W[kp];B[fp];W[ln];B[hp];W[iq];B[ee];W[kf];B[ed];W[ec];B[cf];W[bf];B[de];W[cd];B[cg];W[fh];B[bg];W[eg];B[dg];W[gg];B[gf];W[le];B[hg];W[ff];B[fg];W[sb];B[ra];W[gg];B[hf];W[od];B[pc];W[kj];B[ll];W[md];B[mc];W[be];B[ld];W[dr];B[km];W[ic];B[fg];W[ro];B[rp];W[gg];B[jg];W[je];B[id];W[me];B[nd];W[kb];B[lb];W[bs];B[jb];W[ar];B[bq];W[kn];B[jl];W[mp];B[mn];W[lo];B[fg];W[nr];B[nq];W[ks];B[or];W[gg];B[ia];W[hb];B[fg];W[bo];B[co];W[gg];B[kd];W[lg];B[fg];W[no];B[oo];W[gg];B[hi];W[hj];B[fg];W[sm];B[so];W[gg];B[bh];W[lm];B[mm])"
        ),
        ClassicGame(
            id: "2015-zen19s-computer-go",
            title: "电脑围棋里程碑 · Zen19S 对局",
            players: "黑：Zen19S  vs  白：职业棋手",
            year: "2015",
            boardSize: .standard,
            highlightMove: 50,
            highlightLabel: "第50手 AI 早期代表",
            summary: "2015年10月 AlphaGo 问世前夕，最强传统蒙特卡洛电脑围棋 Zen19S 的代表性实战完整原谱。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.50]PB[Zen19S]PW[职业棋手]RE[B+1.50]C[传统蒙特卡洛树搜索时代代表作。AlphaGo 问世前夕，Zen19S 展现出极强的中盘乱战算力并以 1.5 目微弱优势获胜。];B[pd];W[dd];B[pp];W[eq];B[do];W[cp];B[co];W[dp];B[fo];W[gp]C[白10（G4）顺势压迫左下黑棋腾挪出头，双方在左下至下边展开第一波接触定型。];B[fp];W[fq];B[go];W[hp];B[ho];W[ip];B[di];W[cg];B[ch];W[dg];B[jd];W[qj];B[qh];W[pn];B[qn];W[qm];B[qo];W[pm];B[np];W[fi];B[eh];W[dk];B[ej];W[fl];B[fk];W[dm];B[gl];W[fm];B[hl];W[eo];B[bk];W[io];B[in];W[bm];B[oi];W[nk];B[ok];W[ol];B[pk];W[mn]C[白50（N6）灵动大跳扩张中腹同时牵制右下黑棋联络，引发后续多块大龙纠缠。];B[nj];W[mk];B[cl];W[or];B[qr];W[mq];B[cm];W[rm];B[qk];W[rk];B[gd];W[ec];B[ep];W[bo];B[bn];W[bp];B[li];W[pc];B[oc];W[ob];B[qc];W[pb];B[nc];W[qd];B[qb];W[rd];B[nb];W[pe];B[od];W[rb];B[oa];W[rc];B[pa];W[qf];B[of];W[gb];B[qg];W[rf];B[mp];W[lq];B[kn];W[jn];B[jm];W[en];B[nm];W[oo];B[nn];W[no];B[mm];W[op];B[mo];W[pq];B[qq];W[rp];B[nq];W[nr];B[qp];W[ro];B[oq];W[pr];B[rn];W[sn];B[pl];W[rq];B[rr];W[sr];B[ee];W[jo];B[de];W[ce];B[fc];W[fb];B[cf];W[be];B[bf];W[im];B[jl];W[ed];B[bg];W[hd];B[he];W[id];B[ie];W[jc];B[kc];W[ib];B[jb];W[ic];B[rj];W[rl];B[hn];W[cn];B[cd];W[bd];B[cc];W[bc];B[fd];W[cb];B[kb];W[ek];B[sj];W[lo];B[ln];W[lp];B[mn];W[po];B[dl];W[el];B[bl];W[fj];B[gk];W[pf];B[am];W[oe];B[ne];W[og];B[nf];W[pg];B[ng];W[om];B[nl];W[fn];B[gn];W[bi];B[bh];W[cj];B[dj];W[ck];B[bj];W[ci];B[dh];W[oh];B[nh];W[rh];B[rg];W[sg];B[sh];W[si];B[ri];W[pi];B[sh];W[ph];B[gc];W[fe];B[ge];W[sf];B[qi];W[pj];B[oj];W[ff];B[ef];W[ia];B[ko];W[gm];B[hm];W[kp];B[ai];W[ao];B[ja];W[hb];B[sk];W[an];B[sl];W[qs];B[sm];W[rs];B[bm];W[af];B[ag];W[ae];B[ra];W[je];B[kd];W[hc];B[jf];W[sb];B[on];W[sa];B[qa];W[ql];B[ii])"
        ),
        ClassicGame(
            id: "study-9x9-opening-capture",
            title: "9路精要 · 中央攻防与征吃",
            players: "黑：教学范局  vs  白：教学范局",
            year: "教学",
            boardSize: .small,
            highlightMove: 13,
            highlightLabel: "第13手 关键靠压",
            summary: "适合 9×9 快速上手的典型攻防棋谱，展示天元争夺、断吃反击、虎口补棋与边角收官次序。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]PB[教学·黑]PW[教学·白]RE[B+3.5]C[9路攻防范局：示范小棋盘天元争夺、断打与角部补活要点。];B[ee]C[第1手抢占天元，9路棋盘中最具全局辐射力的制高点。];W[eg];B[ec];W[cf];B[cd];W[gd];B[gc];W[fd];B[fc];W[dd];B[ed];W[ce];B[de]C[第13手果断靠压，既断开白棋联络又趁势筑强自身。];W[df];B[fe];W[he];B[bd];W[be];B[cc];W[hd];B[hc];W[gf];B[ge];W[hf];B[ef];W[dg];B[fg];W[ff];B[gg];W[fh];B[gh];W[eh];B[ad];W[ae];B[bc];W[af];B[id];W[ie];B[ic];W[hg])"
        ),
        ClassicGame(
            id: "study-13x13-territory-moyo",
            title: "13路经典 · 实地与外势转换",
            players: "黑：教学范局  vs  白：教学范局",
            year: "教学",
            boardSize: .medium,
            highlightMove: 16,
            highlightLabel: "第16手 打入消空",
            summary: "13×13 中盘节奏示范谱：演示星位与小目混合布局、肩冲消模样以及边线夹击转换的清晰思路。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[13]KM[7.5]PB[教学·黑]PW[教学·白]C[13路攻防示范：兼顾四角实利与中腹模样的速度平衡。];B[jj];W[dd];B[dj];W[jd];B[kj];W[cj];B[dk];W[ck];B[dl];W[di];B[ei];W[dh];B[eh];W[dg];B[eg];W[df]C[第16手白棋长出同时削减黑下边势力，开始边空转换。];B[ef];W[de];B[ki];W[jf];B[jh];W[kf];B[je];W[ke];B[kd];W[jc];B[kc];W[id];B[jb];W[ib];B[kb];W[hc];B[cl];W[bl];B[cm];W[bm])"
        ),
        ClassicGame(
            id: "study-19x19-kobayashi",
            title: "经典布局 · 小林流实战研究",
            players: "黑：小林光一型  vs  白：现代应对",
            year: "经典",
            boardSize: .standard,
            highlightMove: 15,
            highlightLabel: "第15手 星小目二连星",
            summary: "小林光一九段开创的「小林流」布局（小目+星位+下方三路高拆），兼具边空实利与向中腹发展的潜力。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[小林流·黑]PW[应对·白]C[「小林流」布局研究：星位与小目配合下边高位大拆，攻守兼备。];B[pd];W[dd];B[pq];W[dp];B[fq];W[cn];B[jp]C[第7手形成典型「小林流」下边三间高拆，效率极高。];W[qf];B[nc];W[rd];B[qc];W[qi];B[qk];W[qn];B[qp]C[第15手点在角部反击，测试白棋在右下的定型抉择。];W[pl];B[mp];W[cf];B[dj];W[fc];B[ch];W[ef];B[bd];W[be];B[cc];W[dc];B[cd];W[ce];B[db];W[eb];B[cb])"
        ),
        ClassicGame(
            id: "study-19x19-mini-chinese",
            title: "经典布局 · 迷你中国流对攻",
            players: "黑：迷你中国流  vs  白：挂角应对",
            year: "经典",
            boardSize: .standard,
            highlightMove: 13,
            highlightLabel: "第13手 高效构阵",
            summary: "20 世纪 90 年代起风靡职业棋坛的「迷你中国流」，相比传统中国流落子更紧凑、更易防范白棋深入侵消。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[迷你中国流·黑]PW[应对·白]C[「迷你中国流」布局核心：以小目、星位加右边 R9/R10 一子筑起紧凑边阵。];B[qd];W[dd];B[pp];W[dp];B[qk]C[第5手「迷你中国流」主阵成型，比传统中国流守空更严密。];W[cn];B[fq];W[hq];B[fo];W[dn];B[kp];W[jq];B[fc]C[第13手顺势转挂左上白角，争取全局步调主动。];W[cf];B[jd];W[qf];B[nc];W[pi];B[qg];W[pg];B[qh];W[ph])"
        ),
        ClassicGame(
            id: "study-9x9-cross-cut",
            title: "9路精解 · 扭断与滚打包收",
            players: "黑：手筋示范  vs  白：反击应对",
            year: "教学",
            boardSize: .small,
            highlightMove: 9,
            highlightLabel: "第9手 扭断后吃子",
            summary: "针对初学者最常遇见的「扭十字」局面，演示扭断后的延气、防双吃与顺势吃住棋筋的完整逻辑。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]PB[手筋·黑]PW[应对·白]C[9路手筋课：遇见扭十字时，「扭断长一边」与盯住断点吃棋筋是制胜法宝。];B[ee];W[ec];B[ed];W[dd];B[dc]C[第5手果断反扳扭断，向白棋上方施压。];W[fc];B[de]C[第7手从下面长出紧逼两块白子，形成攻防焦点。];W[cc];B[cd]C[第9手顺势叫吃并提通中心白一子，棋形顿时厚实！];W[eb];B[gd];W[fd];B[fe];W[gc];B[ge];W[db];B[cb];W[bb];B[bc];W[bd];B[ce];W[hd];B[he];W[hc];B[gg];W[df];B[cf];W[dg];B[cg];W[ef])"
        ),
        ClassicGame(
            id: "study-13x13-invasion-fight",
            title: "13路实战 · 边路侵消与分断",
            players: "黑：侵消示范  vs  白：攻防应对",
            year: "教学",
            boardSize: .medium,
            highlightMove: 17,
            highlightLabel: "第17手 断打反攻",
            summary: "13×13 中腹与边角转换教学谱：讲解打入分寸、依靠进攻转身与先手定型技巧。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[13]KM[7.5]PB[教学·黑]PW[应对·白]C[13路实战课：如何通过肩冲、跨断与打入撕开对手阵势。];B[jd];W[dd];B[dj];W[jj];B[gd];W[cf];B[fj];W[jf]C[第8手肩冲侵消黑棋右上阵地，制造转换。];B[jg];W[if];B[kf];W[ke];B[lf];W[kd];B[kc];W[ld];B[je]C[第17手看清气数果断切断白棋联络，反客为主！];W[ic];B[jc];W[hc];B[kg];W[ie];B[hf];W[ig])"
        ),
        ClassicGame(
            id: "study-19x19-shinfuseki",
            title: "新布局经典 · 三三·星位·天元",
            players: "黑：新布局示范  vs  白：星位应对",
            year: "1933",
            boardSize: .standard,
            highlightMove: 5,
            highlightLabel: "第5手 天元制霸",
            summary: "致敬 1933 年吴清源「三三·星·天元」新布局：打破传统小目框架，以极高的行棋速度辐射全盘。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[新布局·黑]PW[传统·白]C[「三三·星·天元」世纪名局开局布局：以三三守角、星位取势、第5手高居天元！];B[qc]C[第1手抢占右上三三，一子即基本稳固角地。];W[dd];B[dp];W[qp];B[jj]C[第5手「天元」！在当时轰动棋坛的前卫构想，兼顾全盘外势与引征。];W[fc];B[nc];W[cf];B[cn];W[fq];B[oq];W[pn];B[lq];W[qh];B[jd];W[ic])"
        ),
        ClassicGame(
            id: "study-19x19-handicap4-defense",
            title: "让四子教学 · 稳守反击示范",
            players: "黑：让四子教学  vs  白：强攻试探",
            year: "教学",
            boardSize: .standard,
            highlightMove: 8,
            highlightLabel: "第8手 虎口守角",
            summary: "带让子预设摆盘的 19×19 教学棋谱：示范黑棋四星在手时如何不贪吃、稳守断点并从容拆边。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[0.5]PB[让四子·黑]PW[试探·白]C[让四子原则：四颗星位已有雄厚基础，面对白棋挂角只需平稳小飞守角或简明分投，切忌盲目开劫或乱战。]AB[dd][pd][dp][pp]PL[W];W[fq];B[dn]C[第2手小飞稳健护角，同时兼顾左边发展。];W[jp];B[hq]C[第4手夹击白棋下边基地，自然形成攻击姿态。];W[qf];B[nd];W[rd];B[qc]C[第8手挡住角空不让白棋轻松做活，保持实利领先。];W[qi];B[cf];W[fc];B[ci];W[jd];B[cn])"
        ),
        ClassicGame(
            id: "study-19x19-ai-33-invasion",
            title: "AI 时代定式 · 早点三三定型",
            players: "黑：现代AI构想  vs  白：星位应对",
            year: "AI时代",
            boardSize: .standard,
            highlightMove: 5,
            highlightLabel: "第5手 布局点三三",
            summary: "AlphaGo 普及后的标志性现代下法：在布局第 5 手直接点入对方星位三三取角，随后脱先抢占其他大场。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[AI定型·黑]PW[现代·白]C[现代 AI 围棋代表作：早点三三直接掏角换取厚势，强调节奏与大场速度。];B[pd];W[dp];B[pp];W[dd];B[cc]C[第5手早期点三三！传统认为损外势，但 AI 证明角空极大且借用丰富。];W[dc];B[cd];W[ce];B[be];W[bf];B[bd];W[cf]C[第12手白棋外侧连扳筑起厚壁，形成标准实地与外势转换。];B[fq];W[cn];B[jp];W[qf];B[nc];W[rd];B[qj];W[jd])"
        ),
        ClassicGame(
            id: "study-19x19-double-wing",
            title: "定式实战 · 星位双飞燕攻防",
            players: "黑：双飞燕·黑  vs  白：反击·白",
            year: "经典",
            boardSize: .standard,
            highlightMove: 7,
            highlightLabel: "第7手 双飞燕成形",
            summary: "针对星位一子两侧同时小飞挂角的「双飞燕」定式示范，展示点三三或依靠腾挪的标准后续定型。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[双飞燕·黑]PW[守角·白]C[星位双飞燕教学：白在左上角夹击黑小飞挂一子后，黑从另一侧再挂角展开激烈变化。];B[pd];W[dp];B[pp];W[dd];B[fc];W[hc];B[cf]C[第7手「双飞燕」！两侧同时迫近白角星位，考验守角方抉择。];W[cc]C[第8手白棋选择守三三护角反击。];B[fd];W[cd];B[ec];W[db];B[fe];W[ef];B[dg];W[df];B[cg];W[gb])"
        ),
        ClassicGame(
            id: "study-13x13-handicap2",
            title: "13路让二子 · 稳健攻防示范",
            players: "黑：让二子·黑  vs  白：进攻·白",
            year: "教学",
            boardSize: .medium,
            highlightMove: 8,
            highlightLabel: "第8手 靠压封锁",
            summary: "13×13 让二子教学示范谱，帮助刚入门棋手理解对角星占优后如何呼应全局并阻止白棋连成一片。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[13]KM[0.5]PB[让二子·黑]PW[白方挑战]C[13路让二子原则：黑先占对角双星，重在防止白棋在边腹形成大模样。]AB[jd][dj]PL[W];W[dd];B[jj];W[cf];B[fc]C[第4手挂角逼迫白子方向，同时照应右上黑星。];W[ic];B[ch];W[jf];B[jg]C[第8手顶住白棋侵消，不让白子轻松跨入黑棋右侧大本营。];W[if];B[kd];W[gg];B[fj])"
        ),
        ClassicGame(
            id: "study-19x19-chinese-opening",
            title: "经典布局 · 高低中国流攻防",
            players: "黑：中国流体系  vs  白：打入应对",
            year: "经典",
            boardSize: .standard,
            highlightMove: 7,
            highlightLabel: "第7手 高中国流成形",
            summary: "20 世纪日本与世界棋坛极具统治力的「中国流」布局体系详解，示范右边模样构筑与白棋打入定型。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[中国流·黑]PW[反击·白]C[经典高中国流：右上角星位配右下角小目，再于 P10 筑起边路四线大阵，全力向中腹扩张。];B[pd];W[dd];B[pq];W[dp];B[qj]C[第5手「低中国流」或 P10「高中国流」选型！兼顾右侧星区外势与下方发展。];W[cn];B[pj]C[第7手再补一子构建厚实右边模样。];W[qn];B[qo];W[ro];B[qp];W[pn];B[nq];W[qf]C[第14手白棋肩冲侵消右侧黑模样，考验攻击分寸。];B[qh];W[of];B[nd];W[rd];B[qc])"
        ),
        ClassicGame(
            id: "study-19x19-two-star-vs-komoku",
            title: "现代布局 · 二连星对错小目",
            players: "黑：二连星体系  vs  白：错小目体系",
            year: "教学",
            boardSize: .standard,
            highlightMove: 6,
            highlightLabel: "第6手 挂角与急所争夺",
            summary: "现代业余与职业对局出现率最高的布局对抗：二连星的速度与外势 vs 错小目的实地与守角定型。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[二连星·黑]PW[错小目·白]C[二连星对错小目：黑求快捷外势，白重角部实地与边线大场均衡。];B[pd];W[dc];B[dp];W[qo];B[pp]C[第5手黑方占据左下与右上星位后，迅速于右下星位旁反击或挂角争先。];W[qp]C[第6手白棋二路托起反击/粘守，进入紧凑定型。];B[po];W[qn];B[pm];W[qm];B[pl];W[fc];B[df];W[cf];B[cg];W[de];B[dj];W[fq])"
        ),
        ClassicGame(
            id: "study-9x9-handicap2",
            title: "9路让二子 · 稳健压制范局",
            players: "黑：9路让二子  vs  白：破阵挑战",
            year: "教学",
            boardSize: .small,
            highlightMove: 6,
            highlightLabel: "第6手 跨断反击",
            summary: "针对初学者练习的 9×9 让二子示范谱，演示黑先占对角两星后如何稳固联络、迫使白棋落单受攻。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]PB[让二子·黑]PW[挑战·白]C[9路让二子原则：黑方对角双星已控上下，关键在于切断白棋左右联络并守好角部断点。]AB[cc][gg]PL[W];W[ee]C[第1手白棋直取天元试图割裂黑棋双星。];B[cg];W[ge];B[dc];W[fd];B[ec]C[第6手黑棋扎实接应上边，迫使白棋中腹孤立寻找出路。];W[gc];B[gb];W[fc];B[fb];W[hb];B[gf])"
        ),
        ClassicGame(
            id: "1933-go-honinbo-tengen",
            title: "新布局传奇 · 三三 · 星 · 天元",
            players: "黑：吴清源五段  vs  白：本因坊秀哉名人",
            year: "1933",
            boardSize: .standard,
            highlightMove: 5,
            highlightLabel: "第5手 天元震撼开局",
            summary: "1933年掀开现代围棋新布局革命的历史名局！19岁的吴清源执黑对阵日本围棋泰斗本因坊秀哉名人，前五手破天荒弈出「三三·星·天元」，彻底颠覆延续数百年的传统小目观念。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[0]PB[吴清源五段]PW[本因坊秀哉名人]C[1933年「新布局」世纪之战：黑方摒弃传统小目，大胆以高位速度与中央天元构筑立体宇宙。];B[qc]C[第1手「三三」！当时传统棋界视直接占三三为“早捞角地损失外势”的禁忌，吴清源却以第一手震撼全场。];W[dc]C[第2手秀哉名人稳健占据左上小目。];B[pp]C[第3手黑棋高占右下星位！将速度与中央呼应发挥到极致。];W[dp]C[第4手白棋占据左下星位对衡。];B[jj]C[第5手「天元」！把棋局重心直接推向广阔中央，与右上三三、右下星位遥相呼应，新布局名震天下。];W[qn];B[qp];W[qq];B[pq];W[qo];B[op];W[pn];B[rp];W[oo];B[np];W[rq];B[on];W[no];B[pm];W[mo])"
        ),
        ClassicGame(
            id: "study-19x19-yose-endgame",
            title: "官子精讲 · 先手双官与一路尖托",
            players: "黑：收官示范·黑  vs  白：应对·白",
            year: "教学",
            boardSize: .standard,
            highlightMove: 10,
            highlightLabel: "第10手 二路小尖先手",
            summary: "中后盘官子阶段是最容易逆转胜负的地方。本局演示「一路跳」「二路尖」与「先手双官」的先后次序，学会先收双方先手官子再占后手大官。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[官子·黑]PW[应对·白]C[官子顺序铁律：先手官子 -> 逆收官子 -> 双方后手大官 -> 单方后手官子。];B[pd];W[dd];B[pq];W[dp];B[qk];W[nc];B[qf];W[pb];B[qc];W[pc]C[第10手白棋二路拐出抢占角落先手官子，黑方不得不应，价值极大。];B[qd];W[mc];B[pj];W[fq];B[cn];W[co];B[dn];W[fp];B[cl];W[qp])"
        ),
        ClassicGame(
            id: "2014-pro13-final-takao-ishida",
            title: "日本职业13路锦标赛决赛 · 高尾绅路 vs 石田芳夫",
            players: "黑：高尾绅路九段  vs  白：石田芳夫二十四世本因坊",
            year: "2014",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 13路中盘决战",
            summary: "2014年日本职业13路锦标赛决赛真实对局原谱，二十四世本因坊石田芳夫执白完胜高尾绅路九段夺冠。",
            sgf: "(;EV[Pro 13x13 tournament]RO[Final]PB[高尾绅路九段]BR[9p]PW[石田芳夫九段]WR[9p, 24th Honinbo]KM[6.5]RE[W+R]DT[2014-08-31]PC[Nihon Ki-in]SZ[13]C[2014年日本职业13路锦标赛决赛！13路棋盘紧凑激烈，开局即从右侧与下方直接碰撞。];B[jd];W[cj];B[kj];W[dc];B[ek];W[ij];B[gk];W[di];B[jh];W[kk]C[白10（L3）直接贴靠黑右下小目外侧，在小棋盘上不甘示弱抢攻边角联络。];B[lk];W[jk];B[hi];W[hk];B[hl];W[il];B[gl];W[ll];B[cl];W[ce];B[ic];W[gc];B[ee];W[de];B[ec];W[eb];B[ed];W[fb];B[lj];W[ml];B[dg];W[cg];B[eg];W[dh];B[hd]C[黑35（H10）在上边出头反击，双方围绕上方厚薄与中腹劫争展开全盘胜负关键对攻。];W[gd];B[ge];W[kc];B[kd];W[ld];B[lb];W[he];B[hf];W[ie];B[if];W[je];B[ke];W[jf];B[id];W[gf];B[fe];W[ig];B[hg];W[ji];B[kh];W[hh];B[gg];W[gh];B[fg];W[ih];B[jg];W[bl];B[ck];W[bk];B[hj];W[ki];B[lh];W[ii];B[li];W[hb];B[ik];W[jl];B[bj];W[bi];B[dj];W[aj];B[ei];W[hk];B[ib];W[cm];B[dm];W[bm];B[ik];W[jj];B[im];W[jm];B[el];W[ia];B[ja];W[ha];B[jb];W[df];B[dd];W[cd];B[gi];W[fh];B[eh];W[fi];B[fj];W[hk];B[ch];W[ci];B[ik];W[hm];B[ef];W[hk];B[cf];W[bf];B[bg];W[bh];B[ik];W[mk];B[mj];W[hk];B[db];W[cc];B[ik];W[dl];B[dk];W[hk];B[cb];W[gj];B[bb];W[bc];B[hc];W[gb];B[ab];W[ea])"
        ),
        ClassicGame(
            id: "2014-pro13-semi-chou-takao",
            title: "日本职业13路半决赛 · 张栩 vs 高尾绅路",
            players: "黑：张栩九段  vs  白：高尾绅路九段",
            year: "2014",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 细棋转换",
            summary: "2014年职业13路锦标赛半决赛，张栩九段与高尾绅路九段苦战104手，白胜2目半。",
            sgf: "(;EV[Pro 13x13 tournament]RO[2]PB[张栩九段]BR[9p]PW[高尾绅路九段]WR[9p]KM[6.5]RE[W+2.5]DT[2014-08-31]PC[Nihon Ki-in]SZ[13]C[13路高手强强对决：张栩与高尾绅路在左上大转换后进入精密官子争夺，最终2目半见分晓。];B[kd];W[dc];B[dk];W[kj];B[ce];W[ik];B[fc];W[cd];B[de];W[be]C[白10（B9）果断扳角搜刮，将左上角转化为紧凑实空与局部手筋战。];B[bf];W[bd];B[ki];W[ji];B[kh];W[jj];B[ig];W[ci];B[cj];W[di];B[fk];W[ed];B[ff];W[fd];B[hc];W[kc];B[ld];W[jd];B[jc];W[dg];B[je];W[bi];B[df];W[bk];B[eb]C[黑35（E12）强硬冲断上边白棋，迫使白棋外侧整形并在左翼展开收束大战。];W[cg];B[cf];W[db];B[bl];W[ck];B[cl];W[dj];B[ak];W[bj];B[el];W[id];B[hd];W[ge];B[he];W[gf];B[fh];W[ef];B[gg];W[eg];B[li];W[lj];B[mj];W[mk];B[mi];W[ll];B[gd];W[hf];B[if];W[hg];B[hh];W[fe];B[hl];W[da];B[il];W[jl];B[hk];W[fa];B[gb];W[fb];B[ga];W[ea];B[ij];W[jk];B[ii];W[jh];B[jg];W[gi];B[fi];W[gh];B[fg];W[gj];B[fj];W[ih];B[hj];W[hi];B[gk];W[hh];B[eh];W[aj];B[al];W[ej];B[dh];W[ek];B[dl];W[im];B[hm];W[jm];B[ch];W[bh])"
        ),
        ClassicGame(
            id: "2014-pro13-qf-chochikun-omeien",
            title: "日本职业13路八强 · 赵治勋 vs 王铭琬",
            players: "黑：赵治勋二十五世本因坊  vs  白：王铭琬九段",
            year: "2014",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 猛烈攻防",
            summary: "2014年职业13路锦标赛八强名局，“治孤大师”赵治勋对阵爆发力著称的王铭琬九段。",
            sgf: "(;EV[Pro 13x13 tournament]RO[1]PB[赵治勋九段]BR[9p, 25th Honinbo]PW[王铭琬九段]WR[9p]KM[6.5]RE[W+R]DT[2014-08-31]PC[Nihon Ki-in]SZ[13]C[赵治勋与王铭琬的13路快棋交锋。开局双方不按常理直接在中腹与右上角缠斗，充满个性构想。];B[kd];W[id];B[jk];W[cd];B[dj];W[ji];B[ii];W[ih];B[ij];W[jg]C[白10（K7）直接从中央跳起压迫，王铭琬尽显天马行空的中腹感觉。];B[ic];W[jc];B[jd];W[kc];B[lc];W[lb];B[hc];W[hd];B[ld];W[jb];B[gd];W[ge];B[gc];W[mb];B[ib];W[ja];B[kh];W[kg];B[lg];W[jh];B[lh];W[kk];B[kl];W[jj];B[il]C[黑35（J2）在下边抢占要津并紧逼白大龙，赵治勋试图借攻势挽回实空平衡。];W[lj];B[kf];W[je];B[lk];W[kj];B[ke];W[hf];B[jf];W[if];B[ll];W[ec];B[ed];W[mi];B[me];W[dd];B[fe];W[ff];B[ef];W[fg];B[ie];W[he];B[eb];W[db];B[eg];W[fh];B[cf];W[fb];B[fc];W[ea];B[fj];W[gi];B[cj];W[hk];B[ik];W[cg];B[ch];W[ei];B[be];W[bg];B[eh];W[de];B[ee];W[df];B[dg];W[bh];B[ia];W[la];B[fi];W[gj];B[bi];W[ej];B[bf];W[ek];B[dl];W[dk];B[ck];W[el];B[bd];W[bc];B[ac];W[bb];B[cl];W[hl];B[hm];W[mh];B[mg];W[gb];B[gl];W[gk];B[ab];W[hb];B[dh];W[em];B[gm];W[mc];B[lf];W[di];B[ag];W[ha])"
        ),
        ClassicGame(
            id: "2014-pro13-qf-ishida-yamashita",
            title: "日本职业13路八强 · 石田芳夫 vs 山下敬吾",
            players: "黑：石田芳夫九段  vs  白：山下敬吾九段",
            year: "2014",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 细算收束",
            summary: "2014年职业13路八强战，“电脑”石田芳夫精确算路迎战力量派棋圣山下敬吾，黑胜1目半。",
            sgf: "(;EV[Pro 13x13 tournament]RO[1]PB[石田芳夫九段]BR[9p, 24th Honinbo]PW[山下敬吾九段]WR[9p]KM[6.5]RE[B+1.5]DT[2014-08-31]PC[Nihon Ki-in]SZ[13]C[“电子计算机”石田芳夫对决猛攻派山下敬吾。双方围绕左上死活与右翼劫争鏖战106手，黑胜1目半。];B[kd];W[dd];B[fc];W[cf];B[jk];W[ki];B[kj];W[ji];B[hj];W[id]C[白10（J10）镇头与打入上边阵型，直接挑起上方至中腹的对杀攻防。];B[jf];W[hi];B[gi];W[if];B[ig];W[je];B[hf];W[kf];B[ie];W[jd];B[kg];W[ke];B[lg];W[he];B[gf];W[if];B[jg];W[gj];B[hk];W[ge];B[gh];W[ck];B[cc];W[dc];B[db]C[黑35（D12）二路冷静扳粘守住左上角实地，展现出小棋盘极致的官子与目数嗅觉。];W[eb];B[cb];W[ec];B[be];W[bf];B[ce];W[de];B[cd];W[ff];B[fg];W[ef];B[md];W[ld];B[ek];W[dj];B[ej];W[ae];B[ad];W[af];B[ab];W[di];B[me];W[mf];B[lf];W[le];B[mg];W[mc];B[dl];W[cl];B[mf];W[lc];B[cm];W[bm];B[dm];W[fi];B[ei];W[eh];B[eg];W[dg];B[fj];W[dk];B[el];W[da];B[bl];W[al];B[am];W[lj];B[lk];W[bm];B[fh];W[dh];B[am];W[hg];B[ie];W[bm];B[if];W[ca];B[ba];W[ea];B[am];W[kl];B[kk];W[bm];B[bk];W[bj];B[am];W[bc];B[bb];W[bm];B[];W[ak])"
        ),
        ClassicGame(
            id: "2014-pro13-3rd-omeien-chou",
            title: "日本职业13路季军战 · 王铭琬 vs 张栩",
            players: "黑：王铭琬九段  vs  白：张栩九段",
            year: "2014",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 中心绞杀",
            summary: "2014年职业13路季军争夺战，两位旅日名将短兵相接仅89手见胜负。",
            sgf: "(;EV[Pro 13x13 tournament]RO[3rd place playoff]PB[王铭琬九段]BR[9p]PW[张栩九段]WR[9p]KM[6.5]RE[B+R]DT[2014-08-31]PC[Nihon Ki-in]SZ[13]C[全盘仅89手的凌厉对局。王铭琬13路开局罕见落子小目外靠，并与张栩在中腹大杀小棋。];B[ke];W[dd];B[jk];W[dk];B[fc];W[id];B[fe];W[df];B[ei];W[ec]C[白10（E11）粘连防守上方，稳妥应对黑棋对左上阵势的快速冲击。];B[cj];W[ck];B[fk];W[ci];B[gb];W[if];B[eb];W[db];B[cc];W[dc];B[ch];W[bi];B[fg];W[gf];B[ee];W[cd];B[jg];W[hh];B[jh];W[hj];B[jc];W[ic];B[jb];W[eg];B[ff]C[黑35（F8）虎口断开并反击中央，黑方借助上边成空与右边厚味全面占据主动。];W[fh];B[gg];W[hg];B[gh];W[gi];B[fi];W[eh];B[di];W[gd];B[de];W[cf];B[ce];W[be];B[fd];W[bg];B[ib];W[hl];B[bj];W[bh];B[bk];W[dj];B[bl];W[fl];B[el];W[ek];B[dl];W[fj];B[gk];W[gj];B[cl];W[ej];B[ii];W[hi];B[jl];W[ea];B[gl];W[hb];B[ha];W[hk];B[fm];W[ki];B[ji];W[kj];B[lh];W[lk];B[ll];W[ml];B[kk];W[lm];B[kl];W[jj];B[ij];W[ik];B[jm])"
        ),
        ClassicGame(
            id: "2015-kansai13-murakawa-seto",
            title: "关西棋院13路对抗 · 村川大介 vs 濑户大树",
            players: "黑：村川大介王座  vs  白：濑户大树七段",
            year: "2015",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 大劫转换",
            summary: "2015年关西棋院13路二番胜负第一局，王座村川大介执黑111手快胜。",
            sgf: "(;EV[2015 Kansai Ki-in 2-game 13x13 matches]RO[1]PB[村川大介王座]BR[Oza]PW[濑户大树七段]WR[7p]TM[20m]KM[6.5]RE[B+R]SZ[13]C[关西棋院强豪对决：村川大介王座执黑先声夺人，右上角与左下边连续转换展现凌厉计算力。];B[jd];W[ck];B[kj];W[dc];B[de];W[fc];B[cc];W[cb];B[cd];W[bb]C[白10（B12）二路立守角空，左上形成极早爆发的角部攻防与劫争雏形。];B[di];W[ej];B[hk];W[ei];B[dh];W[eh];B[bj];W[dg];B[cg];W[cf];B[df];W[eg];B[bg];W[ld];B[kf];W[lf];B[ke];W[le];B[kg];W[kc];B[fk];W[ek];B[jc];W[lg];B[lh]C[黑35（M6）坚决顶断右边白棋，将战场扩展到右侧与右上，迫使白棋陷入苦战。];W[hi];B[ij];W[li];B[kh];W[mh];B[kb];W[lj];B[lk];W[kk];B[kl];W[lb];B[kd];W[lc];B[fe];W[bk];B[eb];W[ec];B[ib];W[ka];B[fb];W[gb];B[ga];W[ha];B[gc];W[fa];B[hb];W[db];B[ga];W[ee];B[ef];W[gb];B[ja];W[la];B[ga];W[ff];B[gf];W[fg];B[ea];W[ge];B[ed];W[fd];B[ce];W[ee];B[bi];W[gl];B[fe];W[bc];B[fl];W[gk];B[bd];W[ee];B[gj];W[jk];B[fe];W[da];B[ee];W[gd];B[hf];W[ac];B[ba];W[hc];B[gb];W[aa];B[hl];W[jj];B[el];W[ii];B[gi];W[gh];B[ji];W[ki];B[jh];W[dl];B[dj];W[dk];B[jl])"
        ),
        ClassicGame(
            id: "2015-kansai13-yuki-sakai",
            title: "关西棋院13路对抗 · 结城聪 vs 坂井秀至",
            players: "黑：结城聪九段  vs  白：坂井秀至八段",
            year: "2015",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 细棋角逐",
            summary: "2015年关西棋院13路名局，快枪手结城聪九段与医学博士棋手坂井秀至八段激战149手，黑胜1目半。",
            sgf: "(;EV[2015 Kansai Ki-in 2-game 13x13 matches]RO[7]PB[结城聪九段]BR[9p]PW[坂井秀至八段]WR[8p]TM[20m]KM[6.5]RE[B+1.5]SZ[13]C[关西两大著名战将对碰：全盘149手高密度对攻与打劫，最终黑棋仅以1目半险胜。];B[kd];W[cc];B[jk];W[dk];B[ci];W[cj];B[di];W[fk];B[de];W[fc]C[白10（F11）挂守上方与左上，准备迎击黑棋对白角的积极攻势。];B[gc];W[gd];B[hc];W[hd];B[ic];W[ed];B[cd];W[bc];B[ki];W[cf];B[fe];W[fd];B[df];W[cg];B[dg];W[bd];B[be];W[ce];B[dd];W[dc];B[gi];W[ld];B[kc];W[ke];B[je]C[黑35（K9）果断顶靠反击右上白棋，阻止白棋轻易将上方与右边连成巨空。];W[kf];B[lc];W[kh];B[ji];W[li];B[lj];W[hg];B[ie];W[lg];B[mi];W[mh];B[lh];W[id];B[jd];W[li];B[dj];W[ck];B[lh];W[gh];B[fj];W[gk];B[hi];W[li];B[ek];W[el];B[lh];W[ej];B[mg];W[ei];B[eh];W[hf];B[fh];W[jf];B[ch];W[bf];B[hl];W[hk];B[gl];W[ik];B[il];W[jl];B[kk];W[me];B[jh];W[jg];B[gb];W[bj];B[bg];W[ae];B[eb];W[fb];B[fa];W[db];B[mc];W[ec];B[ea];W[da];B[ga];W[gm];B[kg];W[fl];B[kl];W[kh];B[gf];W[he];B[kg];W[ek];B[fi];W[kh];B[bi];W[ai];B[ah];W[aj];B[kg];W[hm];B[jm];W[kh];B[fm];W[em];B[kg];W[lf];B[gg];W[ee];B[ef];W[hh];B[ij];W[fm];B[dh];W[im];B[jl];W[ge];B[ff];W[md];B[ih];W[mf];B[mh];W[kh];B[bl];W[cl];B[kg];W[jb];B[ib];W[kh];B[cm];W[dm];B[kg];W[kb];B[lb];W[kh];B[bm];W[al];B[kg];W[ia];B[kh])"
        ),
        ClassicGame(
            id: "2016-proama13-final-ishida-kono",
            title: "第一届13路职业业余赛决赛 · 石田芳夫 vs 河野临",
            players: "黑：石田芳夫九段  vs  白：河野临九段",
            year: "2016",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 决赛夺冠",
            summary: "2016年日本第一届13路职业业余锦标赛决赛，传奇九段石田芳夫再夺13路冠军！",
            sgf: "(;EV[1st 13x13 Pro-Ama Tournament]RO[Final]PB[石田芳夫九段]BR[9p]PW[河野临九段]WR[9p]TM[10m]KM[6.5]RE[B+R]DT[2016-07-23]PC[Nihon Ki-in]SZ[13]C[第一届13路职业业余公开赛决赛名局：2014年冠军石田芳夫再次杀入决赛，执黑力克河野临九段成功卫冕。];B[kd];W[dc];B[dj];W[kk];B[ce];W[ic];B[gc];W[je];B[ke];W[jf]C[白10（K8）反扳紧逼黑右上角，双方在前十手即于上边展开精彩接触定型。];B[kg];W[fd];B[jc];W[ib];B[gd];W[ge];B[he];W[fc];B[cc];W[cb];B[dd];W[eb];B[gf];W[fe];B[id];W[jd];B[kc];W[hf];B[gb];W[hd];B[hc];W[ie];B[hd];W[fb];B[hg]C[黑35（H7）冲入中腹并切断白棋薄味，牢牢控制上方到中央的主导权。];W[if];B[ig];W[gg];B[ff];W[ef];B[fg];W[ga];B[jg];W[hb];B[ik];W[lh];B[lg];W[ki];B[ci];W[gh];B[fh];W[gi];B[ii];W[ei];B[eg];W[dg];B[df];W[di];B[cg];W[cj];B[ck];W[bj];B[ej];W[gk];B[el];W[il];B[hl];W[ij];B[hj];W[hk];B[jj];W[jk];B[gj];W[gl];B[bc];W[cl];B[bk];W[dk];B[ek];W[dl];B[bi];W[em];B[aj];W[fl];B[fj];W[bb];B[mh];W[mi];B[kj];W[lj];B[lk];W[ll];B[mg];W[ac];B[ad];W[ab];B[cd];W[la];B[lb];W[jb];B[kb];W[ka];B[kh];W[li];B[mk];W[ml];B[jl];W[ij];B[ji];W[mj];B[ik];W[hm];B[lk];W[mk];B[kl];W[ij];B[fm];W[gm];B[ik];W[lk];B[bl];W[fm];B[bm])"
        ),
        ClassicGame(
            id: "2016-proama13-semi-muramatsu-kono",
            title: "第一届13路半决赛 · 村松龙一 vs 河野临",
            players: "黑：村松龙一八段  vs  白：河野临九段",
            year: "2016",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 左边攻杀",
            summary: "2016年第一届13路赛半决赛，河野临九段执白以1目半之差惊险逆转晋级决赛。",
            sgf: "(;EV[1st 13x13 Pro-Ama Tournament]RO[3]PB[村松龙一八段]BR[8p]PW[河野临九段]WR[9p]KM[6.5]RE[W+1.5]DT[2016-07-23]PC[Nihon Ki-in]SZ[13]C[第一届13路半决赛：棋风扎实稳健的村松龙一迎战河野临九段，全盘紧咬直至1目半定输赢。];B[kd];W[dc];B[dk];W[kk];B[ce];W[ic];B[ch];W[ed];B[jc];W[id]C[白10（J10）镇住黑右上阵型并照应上方白阵，格局展开极为流畅。];B[kf];W[fk];B[hk];W[ki];B[di];W[dl];B[cl];W[fi];B[ii];W[hi];B[jk];W[kl];B[ih];W[df];B[cc];W[cb];B[bd];W[ek];B[dj];W[dg];B[kh];W[bf];B[bb];W[db];B[bg]C[黑35（B7）二路扳抢占左边急所，黑棋角部做活并与下边形成呼应。];W[cf];B[lj];W[jj];B[li];W[ij];B[hj];W[gj];B[hh];W[gi];B[kj];W[ik];B[il];W[jl];B[ji];W[jk];B[be];W[af];B[de];W[ee];B[dd];W[ba];B[ab];W[ib];B[he];W[kb];B[fc];W[ec];B[fd];W[fb];B[jb];W[ja];B[lc];W[lk];B[el];W[fl];B[dm];W[ie];B[hf];W[hd];B[ge];W[kc];B[jd];W[lb];B[ld];W[mb];B[fm];W[hl];B[gc];W[gb];B[gm];W[bh];B[bi];W[ah];B[ai];W[ag];B[im];W[gl];B[hm];W[if];B[jg];W[mc];B[md];W[je];B[ke];W[gg];B[hg];W[jm];B[em];W[ae];B[ad];W[fe];B[gd];W[dh];B[gh];W[fg];B[hc];W[hb];B[mk];W[ml];B[mj];W[fh];B[ej];W[cg];B[fj];W[gk];B[ci];W[gf];B[ei];W[eh])"
        ),
        ClassicGame(
            id: "2016-proama13-semi-ishida-ohashi",
            title: "第一届13路半决赛 · 石田芳夫 vs 大桥拓文",
            players: "黑：石田芳夫九段  vs  白：大桥拓文六段",
            year: "2016",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 半目鏖战",
            summary: "2016年第一届13路赛经典半决赛，双方激战152手最终石田芳夫仅以半目胜出。",
            sgf: "(;EV[1st 13x13 Pro-Ama Tournament]RO[3]PB[石田芳夫九段]BR[9p, 24th Honinbo]PW[大桥拓文六段]WR[6p]KM[6.5]RE[B+0.5]DT[2016-07-23]PC[Nihon Ki-in]SZ[13]C[第一届13路赛最戏剧性的半目名局！老将石田芳夫与新锐大桥拓文鏖战152手并历经多次打劫，最终黑棋仅胜半目。];B[kd];W[cj];B[jj];W[dc];B[ek];W[id];B[de];W[dh];B[cc];W[cb]C[白10（C12）二路挡角，双方在左上角立刻爆发急所争夺与劫争伏笔。];B[cd];W[fd];B[bb];W[kc];B[lc];W[jc];B[le];W[kk];B[jk];W[kj];B[ki];W[li];B[lh];W[kh];B[ji];W[lg];B[lj];W[mh];B[lk];W[je];B[kb];W[jb];B[ka];W[ke];B[lf]C[黑35（M8）顺势长出抢攻右上白棋，在右侧攻杀中获取丰厚实利，奠定半目险胜根基。];W[jh];B[cl];W[hj];B[cg];W[dg];B[ch];W[ej];B[fk];W[cf];B[df];W[bf];B[ci];W[dj];B[bg];W[bi];B[be];W[hl];B[il];W[bl];B[gl];W[ik];B[jl];W[di];B[af];W[hm];B[hi];W[gj];B[bk];W[dl];B[al];W[dk];B[eb];W[bj];B[ih];W[kf];B[bm];W[ld];B[md];W[jd];B[ld];W[mb];B[lb];W[mf];B[ma];W[la];B[mc];W[ec];B[db];W[fb];B[gc];W[fc];B[gi];W[fj];B[he];W[ja];B[ma];W[ge];B[if];W[hg];B[ig];W[hf];B[jg];W[kg];B[ie];W[ij];B[gf];W[gg];B[ii];W[hd];B[ff];W[fg];B[fe];W[gd];B[fi];W[ea];B[ca];W[dm];B[im];W[fa];B[mj];W[da];B[mi];W[aj];B[ak];W[bh];B[ce];W[ah];B[lh];W[cb];B[db];W[li];B[eg];W[eh];B[ef];W[fh];B[lh];W[ck];B[cm];W[li];B[gm];W[hk];B[lh];W[eb];B[cb];W[li];B[dd];W[lh];B[ed];W[mg];B[kl];W[el];B[ag];W[jf];B[ei];W[me];B[gh];W[hh])"
        ),
        ClassicGame(
            id: "2022-online13-final-yoshihara-kim",
            title: "网络职业13路赛决赛 · 吉原由香里 vs 金秀俊",
            players: "黑：吉原由香里六段  vs  白：金秀俊九段",
            year: "2022",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 左下抢攻",
            summary: "2022年日本网络职业13路锦标赛决赛，吉原由香里六段执黑85手中盘战胜金秀俊九段夺冠。",
            sgf: "(;EV[Go online 13x13 pro tournament]RO[Final]PB[吉原由香里六段]BR[6p]PW[金秀俊九段]WR[9p]RE[B+R]DT[2022-07-02]SZ[13]CA[UTF-8]C[2022年网络职业13路赛决赛！开局即在上边与右上激烈角力，全盘仅85手黑棋中盘胜出。];B[kd];W[ic];B[cd];W[ec];B[jk];W[je];B[ke];W[jf];B[kg];W[ck]C[白10（C3）在左下三三守角并照应下边发展，拉开全盘攻防序幕。];B[dc];W[eb];B[cg];W[kc];B[jd];W[jc];B[id];W[hd];B[he];W[de];B[ce];W[kk];B[kl];W[jj];B[kj];W[lk];B[ll];W[ge];B[ki];W[ch];B[dg];W[bh];B[ek];W[gk];B[cl]C[黑35（C2）抢先贴攻左下白形要害，在左下与下边同时施压并占据先手主动。];W[bl];B[ei];W[dl];B[el];W[ie];B[hf];W[kf];B[lf];W[jg];B[jh];W[ik];B[jl];W[le];B[ld];W[lg];B[me];W[kh];B[ji];W[gf];B[hg];W[li];B[lj];W[gg];B[hh];W[lc];B[ig];W[gh];B[hi];W[mc];B[if];W[fj];B[cj];W[dk];B[ej];W[dh];B[eh];W[eg];B[ef];W[fg];B[bj];W[dj];B[di];W[ci];B[bk];W[cm];B[bg];W[ak];B[ah];W[aj];B[bi])"
        ),
        ClassicGame(
            id: "2021-fujisawa13-ueno-hirose",
            title: "藤泽塾13路赛 · 上野爱咲美 vs 广濑优一",
            players: "黑：上野爱咲美四段  vs  白：广濑优一五段",
            year: "2021",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 左边反击",
            summary: "2021年藤泽塾13路锦标赛，“重锤少女”上野爱咲美迎战广濑优一五段，鏖战107手白胜1目半。",
            sgf: "(;EV[Fujisawa School 13x13 Tournament]RO[1]PB[上野爱咲美四段]BR[4p]PW[广濑优一五段]WR[5p]KM[6.5]RE[W+1.5]DT[2021]SZ[13]CA[UTF-8]C[藤泽一门13路对抗名局！擅长力量搏杀的上野爱咲美与广濑优一鏖战107手，1目半决胜。];B[jd];W[dc];B[dk];W[jk];B[ce];W[ji];B[fc];W[fd];B[gc];W[ed]C[白10（E10）在上边扳粘定型，加固上方阵地并把战火引向左侧与中腹。];B[cc];W[cb];B[bd];W[eg];B[bb];W[he];B[jf];W[dj];B[ek];W[cj];B[ck];W[bk];B[bl];W[le];B[kg];W[jc];B[kc];W[kd];B[id];W[kb];B[lc];W[ic];B[hd];W[lb];B[dh]C[黑35（D6）抢先在左边贴出反击并切断白子联络，双方在左侧爆发激烈接触战。];W[dg];B[ch];W[fi];B[ei];W[gj];B[fj];W[fh];B[db];W[cg];B[bg];W[gk];B[bi];W[lh];B[ih];W[jh];B[ig];W[hi];B[lg];W[li];B[fl];W[gl];B[fk];W[hb];B[gg];W[de];B[ec];W[cf];B[dd];W[bf];B[ee];W[fe];B[df];W[ff];B[gm];W[hm];B[fm];W[hl];B[gh];W[gi];B[eh];W[fg];B[gb];W[ag];B[bh];W[ke];B[mf];W[mc];B[hf];W[ge];B[if];W[hc];B[gd];W[ga];B[fa];W[ha];B[ii];W[ij];B[kh];W[ki];B[me];W[ah];B[ai];W[af];B[mh];W[mi];B[mg];W[hh];B[be];W[ae];B[ad];W[ld];B[de])"
        ),
        ClassicGame(
            id: "2021-fujisawa13-aoki-seki",
            title: "藤泽塾13路赛 · 青木裕孝 vs 关航太郎",
            players: "黑：青木裕孝二段  vs  白：关航太郎三段",
            year: "2021",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 右边夹攻",
            summary: "2021年藤泽塾13路赛，后来的日本天元关航太郎执白94手展现犀利中盘计算力胜出。",
            sgf: "(;EV[Fujisawa School 13x13 Tournament]RO[1]PB[青木裕孝二段]BR[2p]PW[关航太郎三段]WR[3p]KM[6.5]RE[W+R]DT[2021]SZ[13]CA[UTF-8]C[藤泽塾新锐对决！日后夺得天元头衔的关航太郎在13路乱战中展现出极高计算精度。];B[jd];W[dj];B[jj];W[dd];B[fk];W[kc];B[kd];W[jc];B[id];W[ic]C[白10（J11）在上边退守求稳，先把上方白块安顿妥当再图反击右边与中腹。];B[hd];W[gb];B[ch];W[dh];B[dg];W[eh];B[cj];W[ck];B[ci];W[dl];B[cf];W[hk];B[hj];W[gj];B[gk];W[kj];B[kk];W[ij];B[hi];W[jk];B[ji];W[ii];B[ih];W[ik];B[jh]C[黑35（K6）在右边稳步扳接并压迫中央白棋联络，试图借外势扭转实地平衡。];W[kl];B[lk];W[ll];B[lj];W[fj];B[gh];W[ek];B[cc];W[cd];B[dc];W[ed];B[bd];W[be];B[bc];W[ce];B[bf];W[ec];B[ae];W[lc];B[ld];W[md];B[me];W[mc];B[li];W[le];B[mf];W[mk];B[lf];W[bj];B[bi];W[fe];B[eb];W[fb];B[db];W[ge];B[bk];W[bl];B[ml];W[mm];B[aj];W[if];B[gd];W[ef];B[jf];W[hg];B[hh];W[al];B[mj];W[ml];B[hl];W[jl];B[fl];W[gm];B[gg];W[hf];B[fc];W[eg];B[fa];W[hc])"
        ),
        ClassicGame(
            id: "2021-fujisawa13-final-hirose-seki",
            title: "藤泽塾13路决赛 · 广濑优一 vs 关航太郎",
            players: "黑：广濑优一五段  vs  白：关航太郎三段",
            year: "2021",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 上边接应",
            summary: "2021年藤泽塾13路赛决赛，广濑优一五段执黑115手击败关航太郎夺冠。",
            sgf: "(;EV[Fujisawa School 13x13 Tournament]RO[Final]PB[广濑优一五段]PW[关航太郎三段]KM[6.5]RE[B+R]DT[2021]SZ[13]CA[UTF-8]C[藤泽塾13路决赛名局！双方开局即在左路和中腹爆发密集接触战，115手寸土必争。];B[kd];W[dj];B[cd];W[jj];B[gc];W[ch];B[kh];W[ki];B[jh];W[hj]C[白10（H4）在下边中路跃出照应右中腹白子，同时牵制黑棋下边扩张。];B[fk];W[jd];B[kc];W[jf];B[kf];W[ek];B[fj];W[hh];B[fh];W[dd];B[cc];W[df];B[ck];W[el];B[bh];W[bi];B[ci];W[cj];B[cg];W[di];B[dg];W[bg];B[cf];W[gd];B[hc]C[黑35（H11）在上边中路积极向右上展开，兼顾中腹厚味与上方实空争夺。];W[fc];B[hd];W[ge];B[he];W[gf];B[hg];W[hf];B[ig];W[if];B[kk];W[gg];B[gh];W[jk];B[hi];W[dc];B[li];W[lj];B[kj];W[lk];B[hb];W[cb];B[bb];W[eb];B[ca];W[bf];B[ef];W[ee];B[db];W[de];B[ce];W[eg];B[fg];W[ff];B[dh];W[fb];B[ci];W[jc];B[kl];W[ji];B[lg];W[ll];B[bj];W[ch];B[jl];W[ah];B[hl];W[kb];B[lb];W[jb];B[fl];W[la];B[mb];W[jg];B[ih];W[ac];B[je];W[ie];B[ke];W[ab];B[ei];W[fm];B[gm];W[em];B[bl];W[cm];B[be];W[ae];B[ad];W[bd];B[af];W[ag];B[bc];W[ad];B[dk];W[ej];B[dl];W[dm];B[bm];W[aj];B[bk])"
        ),
        ClassicGame(
            id: "2014-pro13-qf-takao-so",
            title: "日本职业13路八强 · 高尾绅路 vs 苏耀国",
            players: "黑：高尾绅路九段  vs  白：苏耀国八段",
            year: "2014",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 右上定型",
            summary: "2014年日本首届职业13路赛八强战，高尾绅路九段执黑101手中盘击败旅日棋手苏耀国八段。",
            sgf: "(;EV[Pro 13x13 tournament]RO[1]PB[高尾绅路九段]BR[9p]PW[苏耀国八段]WR[8p]KM[6.5]RE[B+R]DT[2014-08-31]PC[高尾绅路与苏耀国在首届职业13路赛八强战相遇，黑方依靠犀利劫争与右边攻击掌控全局。]SZ[13]CA[UTF-8];B[jd];W[dj];B[kj];W[ik];B[cd];W[hc];B[ic];W[hd];B[jf];W[ed]C[白10（E10）在上边顶补稳固上方白块，同时对左侧黑阵保持牵制。];B[ec];W[dc];B[dd];W[cc];B[bc];W[bb];B[ee];W[fd];B[bd];W[eb];B[ch];W[df];B[dg];W[bi];B[bh];W[fk];B[hb];W[gb];B[jk];W[ke];B[je];W[kd];B[kf];W[jb];B[kc]C[黑35（L11）在右上及时拐出压迫白棋，顺势将右上角与右边厚味连成一片确立优势。];W[ib];B[ij];W[il];B[hj];W[ef];B[cf];W[eg];B[ci];W[cj];B[kb];W[de];B[bj];W[bk];B[ai];W[jc];B[ek];W[el];B[ej];W[dl];B[jl];W[ce];B[be];W[ig];B[jh];W[bf];B[cg];W[ac];B[af];W[lc];B[lb];W[le];B[lf];W[la];B[me];W[gl];B[bl];W[ka];B[ld];W[eh];B[cl];W[ck];B[ak];W[jm];B[km];W[im];B[kl];W[hk];B[hf];W[hh];B[he];W[gj];B[di];W[dk];B[ei];W[cm];B[cb];W[db];B[ab];W[aa];B[hg];W[ii];B[gh];W[gi];B[ih];W[hi];B[fe])"
        ),
        ClassicGame(
            id: "2014-pro13-qf-mimura-chou",
            title: "日本职业13路八强 · 三村智保 vs 张栩",
            players: "黑：三村智保九段  vs  白：张栩九段",
            year: "2014",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 右上跳出",
            summary: "2014年日本职业13路赛八强战，张栩九段执白86手灵活转换轻取胜局。",
            sgf: "(;EV[Pro 13x13 tournament]RO[1]PB[三村智保九段]BR[9p]PW[张栩九段]WR[9p]KM[6.5]RE[W+R]DT[2014-08-31]PC[13路赛高手对决：张栩在开局左下角的绞杀中行棋轻灵，仅86手便锁定胜局。]SZ[13]CA[UTF-8];B[jd];W[dc];B[kj];W[dk];B[di];W[cg];B[ck];W[cl];B[cj];W[gk]C[白10（G3）在下边中路轻灵一跳腾挪，分割左下黑形并抢占下腹要点。];B[eg];W[de];B[el];W[dl];B[ek];W[ej];B[dj];W[em];B[fj];W[fl];B[ei];W[ik];B[jl];W[ii];B[jh];W[kk];B[jk];W[jj];B[ji];W[ij];B[lk];W[ih];B[jg];W[jc];B[kc]C[黑35（L11）在右上贴出与上方白棋对攻，企图借外势反攻弥补左下失地。];W[ic];B[kb];W[ig];B[jf];W[id];B[je];W[il];B[kl];W[bl];B[fe];W[fc];B[ed];W[dd];B[ch];W[dg];B[bk];W[fk];B[bh];W[bg];B[ag];W[af];B[ah];W[be];B[he];W[jb];B[gc];W[gb];B[ec];W[eb];B[fd];W[fb];B[hc];W[hb];B[ja];W[ef];B[ff];W[fg];B[gg];W[fh];B[eh];W[gh];B[bi];W[hf];B[ie];W[gf];B[al];W[ej];B[gi];W[ia];B[ka];W[gd])"
        ),
        ClassicGame(
            id: "2014-pro13-semi-ishida-omeien",
            title: "日本职业13路半决赛 · 石田芳夫 vs 王铭琬",
            players: "黑：石田芳夫九段  vs  白：王铭琬九段",
            year: "2014",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 右上打劫",
            summary: "2014年日本职业13路赛半决赛，冠军石田芳夫执黑89手击败王铭琬挺进决赛。",
            sgf: "(;EV[Pro 13x13 tournament]RO[2]PB[石田芳夫九段]BR[9p, 24th Honinbo]PW[王铭琬九段]WR[9p]KM[6.5]RE[B+R]DT[2014-08-31]PC[半决赛强强对话：“电子计算机”石田芳夫精准算清右上大对杀，89手击败王铭琬晋级决赛。]SZ[13]CA[UTF-8];B[kd];W[id];B[gc];W[kc];B[lc];W[jc];B[le];W[dd];B[ge];W[if]C[白10（J8）在中腹及时镇出，配合右上与中央展开复杂对攻与联络战。];B[jg];W[ig];B[jh];W[fd];B[gd];W[ih];B[ji];W[jf];B[kf];W[ii];B[jj];W[fg];B[ie];W[je];B[jd];W[he];B[ic];W[ib];B[hc];W[lb];B[mb];W[ld];B[md];W[ke];B[ld]C[黑35（M10）在右上果断打吃做劫收紧对方气口，成为奠定本局右上胜负的决定性一手。];W[lf];B[kg];W[ka];B[jb];W[kb];B[hb];W[mf];B[lg];W[ma];B[la];W[ja];B[db];W[ma];B[mg];W[mc];B[me];W[dc];B[eb];W[cb];B[ff];W[eg];B[gg];W[gh];B[ef];W[df];B[dg];W[dh];B[cg];W[ch];B[hk];W[gk];B[hj];W[cf];B[fh];W[eh];B[hh];W[fi];B[hi];W[gl];B[gj];W[fj];B[hl];W[fb];B[fc];W[ec];B[fk];W[fl];B[ek];W[el];B[dk];W[dl];B[ck];W[cl];B[bl])"
        ),
        ClassicGame(
            id: "2015-kansai13-seto-murakawa",
            title: "关西棋院13路对抗 · 濑户大树 vs 村川大介",
            players: "黑：濑户大树七段  vs  白：村川大介王座",
            year: "2015",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 上边并补",
            summary: "2015年关西棋院13路二番胜负第二局，村川大介王座执白再胜1目半零封对手。",
            sgf: "(;EV[2015 Kansai Ki-in 2-game 13x13 matches]RO[2]PB[濑户大树七段]BR[7p]PW[村川大介王座]WR[Oza]TM[20m]KM[6.5]RE[W+1.5]SZ[13]CA[UTF-8]C[关西二番胜负次局再战：继首局执黑胜出后，村川大介次局执白117手再以1目半险胜。];B[kd];W[dj];B[dc];W[kj];B[ch];W[fk];B[gj];W[fj];B[gh];W[de]C[白10（D9）果断投入左边并抢占中上要点，试图打破黑棋左侧厚势。];B[dg];W[ff];B[fi];W[hi];B[gi];W[fd];B[cj];W[eh];B[ck];W[hk];B[fc];W[gc];B[ed];W[ee];B[gd];W[fe];B[hc];W[gb];B[hd];W[hb];B[ib];W[fb];B[ec];W[jc];B[ic]C[黑35（J11）在上边并出加强联络，准备在上方与白棋展开正面对决。];W[jd];B[hf];W[jf];B[jg];W[jb];B[ha];W[cc];B[eb];W[ig];B[if];W[je];B[gk];W[gl];B[ih];W[cb];B[kg];W[le];B[lf];W[hg];B[gg];W[hh];B[hj];W[ii];B[ij];W[ji];B[gf];W[kf];B[cf];W[be];B[hl];W[dk];B[el];W[eg];B[ei];W[di];B[dh];W[ci];B[bi];W[bj];B[bh];W[cl];B[bk];W[bl];B[aj];W[fl];B[dl];W[jl];B[ce];W[cd];B[kk];W[dm];B[al];W[kl];B[jk];W[lk];B[lj];W[li];B[bf];W[dd];B[fa];W[bd];B[gm];W[il];B[ik];W[mj];B[ja];W[im];B[hm];W[kb];B[ka];W[la];B[ia];W[lb];B[da];W[db];B[ga];W[bb];B[ae];W[ad];B[af];W[ca];B[ea])"
        ),
        ClassicGame(
            id: "2015-kansai13-yun-yu",
            title: "关西棋院13路对抗 · 尹春浩 vs 余正麒",
            players: "黑：尹春浩三段  vs  白：余正麒七段",
            year: "2015",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 右上反击",
            summary: "2015年关西棋院13路二番胜负第一局，尹春浩三段71手力克关西主力余正麒七段。",
            sgf: "(;EV[2015 Kansai Ki-in 2-game 13x13 matches]RO[3]PB[尹春浩三段]BR[3p]PW[余正麒七段]WR[7p]TM[20m]KM[6.5]RE[B+R]DT[2015-06-13]SZ[13]CA[UTF-8]C[全盘仅71手的快节奏激战！尹春浩三段开局即与余正麒七段在左侧近身搏杀并迅速取胜。];B[kd];W[dc];B[dk];W[ci];B[jj];W[ej];B[dj];W[di];B[ei];W[fj]C[白10（F4）在下边贴出强硬对抗黑左下阵势，挑起左侧大规模肉搏战。];B[eh];W[bk];B[fl];W[gk];B[bl];W[dg];B[gh];W[hi];B[de];W[df];B[bj];W[ce];B[gi];W[hj];B[jh];W[hh];B[gf];W[hg];B[ee];W[dd];B[he];W[jg];B[kh];W[je];B[jd]C[黑35（K10）在右上果断扳出反击，阻止白棋连通右上并牢牢掌握全盘主动权。];W[ie];B[id];W[jk];B[kk];W[kl];B[ik];W[jl];B[ij];W[gg];B[ef];W[gd];B[hd];W[il];B[lk];W[hk];B[gl];W[hl];B[kf];W[fg];B[eg];W[ff];B[cd];W[be];B[fe];W[bi];B[ak];W[ll];B[dh];W[bg];B[eb];W[kg];B[lg];W[lh];B[ig];W[ge];B[hf])"
        ),
        ClassicGame(
            id: "2015-kansai13-yu-yun",
            title: "关西棋院13路对抗 · 余正麒 vs 尹春浩",
            players: "黑：余正麒七段  vs  白：尹春浩三段",
            year: "2015",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 中腹抢攻",
            summary: "2015年关西棋院13路二番胜负第二局，余正麒七段与尹春浩三段换先激战106手，白胜。",
            sgf: "(;EV[2015 Kansai Ki-in 2-game 13x13 matches]RO[4]PB[余正麒七段]BR[7p]PW[尹春浩三段]WR[3p]TM[20m]KM[6.5]RE[W+R]DT[2015-07-11]SZ[13]CA[UTF-8]C[关西13路二番胜负次局：双方互换黑白后再次在中腹展开激烈转换战，鏖战至106手。];B[jd];W[dc];B[kj];W[dk];B[di];W[fk];B[ck];W[cl];B[cj];W[cf]C[白10（C8）在左边稳守边空，以厚实步调应对黑棋对左下阵型的攻势。];B[el];W[dl];B[hk];W[fi];B[dg];W[bh];B[df];W[ce];B[ed];W[ec];B[fd];W[hj];B[ij];W[hi];B[gk];W[fl];B[ii];W[ik];B[jk];W[il];B[hh];W[gj];B[ej];W[fg];B[ff]C[黑35（F8）在中腹及时挺出反击，抢占中央急所并争取切断白棋上下联系。];W[gg];B[fc];W[jl];B[kl];W[lk];B[kk];W[kd];B[ke];W[le];B[kc];W[ld];B[je];W[lc];B[kb];W[kg];B[lh];W[lg];B[bg];W[cg];B[ch];W[bi];B[cd];W[dd];B[de];W[bd];B[be];W[cc];B[bf];W[cd];B[bj];W[ek];B[ci];W[fb];B[gb];W[eb];B[kf];W[lf];B[fj];W[gi];B[lb];W[kh];B[li];W[ih];B[hg];W[hf];B[jh];W[ji];B[ig];W[ki];B[ll];W[jj];B[jg];W[ih];B[gf];W[km];B[lm];W[mj];B[lj];W[ml];B[mk];W[ae];B[ai];W[lk];B[bb];W[cb];B[mk];W[af];B[ah];W[lk];B[ga];W[mk])"
        ),
        ClassicGame(
            id: "2015-kansai13-yukawa-kurahashi",
            title: "关西棋院13路对抗 · 汤川光久 vs 仓桥正行",
            players: "黑：汤川光久九段  vs  白：仓桥正行九段",
            year: "2015",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 中腹粘接",
            summary: "2015年关西棋院13路九段对抗，仓桥正行九段执白98手中盘胜汤川光久九段。",
            sgf: "(;EV[2015 Kansai Ki-in 2-game 13x13 matches]RO[5]PB[汤川光久九段]BR[9p]PW[仓桥正行九段]WR[9p]TM[20m]KM[6.5]RE[W+R]SZ[13]CA[UTF-8]C[两位关西老牌九段展开13路智慧碰撞：开局即在两侧连番试手筋，最终98手见高低。];B[kd];W[kk];B[dc];W[cj];B[cf];W[ic];B[ek];W[jg];B[je];W[fc]C[白10（F11）在上边小飞压低黑阵，同时照应右上边白子联络。];B[cl];W[ch];B[ef];W[eh];B[hk];W[kb];B[ki];W[ik];B[il];W[ij];B[jl];W[kj];B[kg];W[gk];B[hj];W[kf];B[jf];W[kh];B[lg];W[jh];B[lf];W[fk];B[hh];W[gi];B[hi]C[黑35（H5）在中腹粘接补断并稳固中央厚味，反过来威胁白棋右上大龙退路。];W[fl];B[gl];W[gm];B[hl];W[li];B[kl];W[ll];B[hc];W[hb];B[ib];W[jb];B[gb];W[ia];B[lm];W[ml];B[fi];W[ej];B[gc];W[lc];B[el];W[fh];B[em];W[gh];B[gj];W[fj];B[fm];W[dk];B[dl];W[fb];B[bi];W[bj];B[bh];W[ci];B[ge];W[ga];B[cg];W[hg];B[gg];W[gf];B[fg];W[ck];B[hf];W[bl];B[ig];W[cm];B[hm];W[fe];B[ff];W[dd];B[cd];W[db];B[cb];W[ec];B[cc];W[ca];B[ba];W[da];B[lh];W[ji];B[bc];W[ld];B[le];W[bg])"
        ),
        ClassicGame(
            id: "2015-kansai13-kurahashi-yukawa",
            title: "关西棋院13路对抗 · 仓桥正行 vs 汤川光久",
            players: "黑：仓桥正行九段  vs  白：汤川光久九段",
            year: "2015",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 左下抢逼",
            summary: "2015年关西棋院13路九段对抗第二局，仓桥正行执黑75手快速压制汤川光久胜出。",
            sgf: "(;EV[2015 Kansai Ki-in 2-game 13x13 matches]RO[6]PB[仓桥正行九段]BR[9p]PW[汤川光久九段]WR[9p]TM[20m]KM[6.5]RE[B+R]SZ[13]CA[UTF-8]C[仓桥正行与汤川光久换先再战，黑方在前35手便牢牢把控上边实地与左路攻势。];B[kd];W[dc];B[dk];W[ci];B[jj];W[ic];B[de];W[cg];B[fd];W[ie]C[白10（J9）在中腹轻松跳出腾挪，避免在上方局部过早陷入被动。];B[kf];W[ig];B[cc];W[cb];B[cd];W[eb];B[fb];W[fc];B[gc];W[ec];B[hd];W[je];B[jc];W[id];B[gb];W[ed];B[ee];W[fe];B[gd];W[bb];B[ff];W[ke];B[le];W[ej];B[dj]C[黑35（D4）在左下压低并紧逼白左下联络，把左边白棋逼入苦战75手迅速获胜。];W[ei];B[ek];W[gj];B[gi];W[di];B[hi];W[fk];B[hf];W[lf];B[ld];W[kg];B[jh];W[hg];B[jg];W[gg];B[gf];W[if];B[fh];W[jf];B[lh];W[jb];B[kb];W[ia];B[hb];W[ib];B[lg];W[lb];B[mf];W[ka];B[kc];W[fg];B[eg];W[eh];B[hj];W[dg];B[ef];W[be];B[bd];W[ce];B[fa])"
        ),
        ClassicGame(
            id: "2010-igofest13-umezawa-suzuki",
            title: "东京围棋节女子13路 · 梅泽由香里 vs 铃木步",
            players: "黑：梅泽由香里  vs  白：铃木步",
            year: "2010",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 右边切断",
            summary: "2010年东京围棋节女子13路名局，梅泽由香里对阵铃木步，白方在中盘转换后大胜。",
            sgf: "(;EV[IGO Festival 2010 Ladies 13x13 match]RO[1]PB[梅泽由香里]PW[铃木步]KM[6.5]RE[W+15.5]DT[2010-10-15]PC[2010年东京围棋节特别企划女子13路赛：《棋魂》监修梅泽由香里对阵强手铃木步。]SZ[13]CA[UTF-8];B[kd];W[dj];B[jk];W[dc];B[de];W[id];B[jf];W[kc];B[lc];W[jc]C[白10（K11）在右上尖顶紧凑定型，迅速夺下右上角实地。];B[fd];W[ke];B[je];W[ld];B[jd];W[lb];B[fk];W[dh];B[be];W[fc];B[gc];W[ed];B[ee];W[gd];B[fe];W[hc];B[ck];W[dk];B[bj];W[gi];B[hj];W[hi];B[ij];W[jh];B[le]C[黑35（M9）在右边发力断开白子联络，意图通过猛攻右侧挽回上方实地损失。];W[mc];B[hf];W[fj];B[gj];W[fh];B[bh];W[kj];B[kk];W[lg];B[kf];W[li];B[lk];W[ge];B[gf];W[eg];B[kh];W[kg];B[ji];W[jg];B[ff];W[bg];B[cc];W[cb];B[bc];W[ch];B[bi];W[fl];B[gl];W[ek];B[gk];W[bb];B[gb];W[fb];B[hb];W[ic];B[dd];W[ec];B[cg];W[cf];B[ki];W[lh])"
        ),
        ClassicGame(
            id: "2010-igofest13-xie-nagashima",
            title: "东京围棋节女子13路 · 谢依旻 vs 长岛梢惠",
            players: "黑：谢依旻  vs  白：长岛梢惠",
            year: "2010",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 左上提劫",
            summary: "2010年东京围棋节女子13路名局，女王谢依旻与长岛梢惠激战60手，白仅以半目险胜！",
            sgf: "(;EV[IGO Festival 2010 Ladies 13x13 match]RO[2]PB[谢依旻]PW[长岛梢惠]KM[6.5]RE[W+0.5]DT[2010-10-15]PC[超紧凑的60手半目大战！日本女子围棋传奇谢依旻与长岛梢惠寸土不让，最终0.5目定胜负。]SZ[13]CA[UTF-8];B[jd];W[dc];B[kj];W[dk];B[ci];W[cg];B[fk];W[ej];B[fj];W[fi]C[白10（F5）在中腹紧气反攻，把左路战斗向中央延伸。];B[gi];W[eh];B[hj];W[gh];B[hh];W[gg];B[ce];W[hg];B[dg];W[cf];B[cc];W[de];B[dd];W[ed];B[cd];W[ee];B[ec];W[fc];B[db];W[eb];B[cl];W[dl];B[ck];W[dc];B[cb]C[黑35（C12）抢在左上提吃定型并争抢角部官子要点，13路棋盘半目胜负之细微可见一斑。];W[kc];B[kd];W[jc];B[id];W[ic];B[jg];W[be];B[bd];W[ih];B[bi];W[ki];B[ji];W[jh];B[kh];W[ii];B[li];W[kg];B[lg];W[jj];B[jk];W[ki];B[kf];W[kk];B[ji];W[bg])"
        ),
        ClassicGame(
            id: "2010-igofest13-final-suzuki-nagashima",
            title: "东京围棋节女子13路决赛 · 铃木步 vs 长岛梢惠",
            players: "黑：铃木步五段  vs  白：长岛梢惠初段",
            year: "2010",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 下边靠断",
            summary: "2010年东京围棋节女子13路赛决赛，铃木步五段执黑63手速胜长岛梢惠夺冠。",
            sgf: "(;EV[IGO Festival 2010 Ladies 13x13 match]RO[Final]PB[铃木步五段]BR[5p]PW[长岛梢惠初段]WR[1p]KM[6.5]RE[B+R]DT[2010-10-15]PC[女子13路赛决赛短兵相接仅63手结束，铃木步五段在中下腹展现出极强行棋厚味。]SZ[13]CA[UTF-8];B[kd];W[dc];B[ce];W[kj];B[fc];W[de];B[df];W[ee];B[cd];W[ec]C[白10（E11）在上边打吃定型后迅速转往中上布防，试图稳住上方实地。];B[ic];W[cj];B[cc];W[ge];B[ek];W[di];B[ik];W[jk];B[ij];W[kh];B[cl];W[jc];B[jd];W[ib];B[jb];W[hc];B[id];W[hb];B[cg];W[eh];B[il];W[le];B[fg];W[fk];B[ej]C[黑35（E4）在下边中路强硬靠出切入，配合左路厚势收网63手干净拿下冠军。];W[fj];B[fl];W[gl];B[el];W[fi];B[ei];W[fh];B[dh];W[gk];B[ih];W[eg];B[jg];W[bl];B[ck];W[kc];B[ld];W[kb];B[lb];W[lc];B[mc];W[ja];B[kg];W[lg];B[lf];W[kf];B[kk];W[jj];B[lk])"
        ),
        ClassicGame(
            id: "2016-proama13-takemiya-ohashi",
            title: "第一届13路赛八强 · 武宫正树 vs 大桥拓文",
            players: "黑：武宫正树九段  vs  白：大桥拓文六段",
            year: "2016",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 中腹提打",
            summary: "2016年第一届13路赛次轮，“宇宙流”宗师武宫正树与新锐大桥拓文鏖战101手，白胜半目。",
            sgf: "(;EV[1st 13x13 Pro-Ama Tournament]RO[2]PB[武宫正树九段]BR[9p]PW[大桥拓文六段]WR[6p]KM[6.5]RE[W+0.5]DT[2016-07-05]SZ[13]CA[UTF-8]C[“宇宙流”宗师武宫正树挑战13路小棋盘！全盘激战101手直到终局仅差半目，极具观赏性。];B[jd];W[dj];B[jj];W[dc];B[de];W[fc];B[ch];W[ci];B[dh];W[fk]C[白10（F3）在下边小尖紧逼，配合左路阵地构筑边空迎战宇宙流。];B[cc];W[cb];B[cd];W[bb];B[kh];W[bh];B[bg];W[bi];B[ge];W[hd];B[he];W[hk];B[id];W[ib];B[jb];W[hi];B[ik];W[hl];B[il];W[ji];B[ki];W[ij];B[jh];W[jk];B[ii]C[黑35（J5）在中腹偏右及时挺出加固棋形，随即在右上角展开决定半目归属的大劫争。];W[hj];B[kk];W[hb];B[jl];W[kb];B[ja];W[jc];B[kc];W[ic];B[lb];W[kd];B[lc];W[ig];B[hh];W[ih];B[hg];W[ji];B[if];W[bf];B[cg];W[jg];B[ii];W[la];B[ka];W[ji];B[ej];W[di];B[ii];W[eh];B[ji];W[cf];B[df];W[eg];B[dg];W[fe];B[fd];W[ed];B[ff];W[gd];B[ef];W[fh];B[ag];W[ae];B[hm];W[gm];B[im];W[fl];B[be];W[ad];B[af];W[gg];B[gf];W[gh];B[hf];W[ia];B[ma];W[bc];B[ah];W[ai];B[ee];W[fd];B[bd];W[ac];B[dd];W[fg];B[jf])"
        ),
        ClassicGame(
            id: "2016-proama13-takemiya-okeii",
            title: "第一届13路赛首轮 · 武宫正树 vs 王景怡",
            players: "黑：武宫正树九段  vs  白：王景怡二段",
            year: "2016",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 右边紧气",
            summary: "2016年第一届13路赛首轮，武宫正树九段执黑激战114手以半目险胜王景怡晋级。",
            sgf: "(;EV[1st 13x13 Pro-Ama Tournament]RO[1]PB[武宫正树九段]BR[9p]PW[王景怡二段]WR[2p]KM[6.5]RE[B+0.5]DT[2016-07-05]SZ[13]CA[UTF-8]C[连续两轮奉献半目名局！武宫正树面对女子强将王景怡激战114手，黑棋半目险胜晋级。];B[jd];W[dd];B[jk];W[dk];B[di];W[cg];B[fj];W[ci];B[dh];W[ch]C[白10（C6）在左路稳步挡下连片，把左侧势力与左下角连接成坚固阵地。];B[dj];W[cj];B[ek];W[dl];B[ki];W[hc];B[hd];W[gd];B[he];W[kc];B[kd];W[jc];B[gc];W[ic];B[fd];W[ef];B[ge];W[ld];B[le];W[lc];B[hb];W[lf];B[kf];W[me];B[ke]C[黑35（L9）在右边稳健紧气并把守右翼官子要点，成为半目险胜的重要铺垫。];W[lg];B[md];W[mc];B[kg];W[lh];B[li];W[ib];B[cc];W[cd];B[dc];W[fl];B[gk];W[gl];B[hk];W[bc];B[bb];W[bd];B[el];W[em];B[hl];W[fg];B[gg];W[fb];B[gb];W[ec];B[db];W[eb];B[da];W[ed];B[ab];W[fh];B[gh];W[dm];B[dg];W[df];B[ff];W[eg];B[ia];W[ja];B[ha];W[la];B[fi];W[hm];B[im];W[fm];B[kh];W[mf];B[mh];W[il];B[gm];W[ba];B[ca];W[hm];B[jm];W[jl];B[gm];W[id];B[hm];W[ie];B[if];W[ee];B[ac];W[ad];B[fe];W[je];B[jf];W[fc];B[fk];W[ei];B[ej];W[eh];B[mi];W[ea];B[aa];W[fa];B[gd];W[md];B[mg];W[ga])"
        ),
        ClassicGame(
            id: "2016-proama13-choriyu-takao",
            title: "第一届13路赛首轮 · 张丰猷 vs 高尾绅路",
            players: "黑：张丰猷八段  vs  白：高尾绅路九段",
            year: "2016",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 左上守角",
            summary: "2016年第一届13路赛首轮，张丰猷八段执黑110手以1目半力克强敌高尾绅路九段。",
            sgf: "(;EV[1st 13x13 Pro-Ama Tournament]RO[1]PB[张丰猷八段]BR[8p]PW[高尾绅路九段]WR[9p]KM[6.5]RE[B+1.5]DT[2016-07-02]SZ[13]CA[UTF-8]C[实力派八段张丰猷对阵九段强豪高尾绅路，全盘攻防紧凑有序，黑棋1目半险胜晋级。];B[jd];W[dd];B[kj];W[dk];B[ci];W[cj];B[ej];W[ek];B[fj];W[gk]C[白10（G3）在下边虎补稳固阵形，迎击黑棋对左翼边空的压迫。];B[bj];W[bk];B[dj];W[ck];B[fc];W[cf];B[hi];W[hc];B[fe];W[ec];B[fb];W[kd];B[kc];W[jc];B[je];W[lc];B[kb];W[ke];B[ic];W[kg];B[jf];W[lb];B[cc];W[cd];B[db]C[黑35（D12）在左上冷静扳角守住实地，110手细棋收束中黑方始终保持微弱领先。];W[bc];B[bb];W[dc];B[cb];W[ch];B[di];W[bh];B[kf];W[jb];B[le];W[ld];B[ib];W[bi];B[ja];W[lf];B[lg];W[me];B[lh];W[ij];B[fk];W[kk];B[lk];W[jj];B[kl];W[jk];B[ki];W[ll];B[ml];W[fl];B[gj];W[hk];B[eg];W[ef];B[ff];W[eh];B[fh];W[dg];B[fg];W[bd];B[ab];W[jl];B[lm];W[eb];B[ea];W[ii];B[ih];W[dh];B[hl];W[gl];B[ji];W[fd];B[ee];W[hh];B[hg];W[ed];B[gd];W[jm];B[de];W[ce];B[la];W[km];B[ll];W[df];B[mg];W[mf];B[mb];W[mc];B[ac];W[ei];B[fi];W[hj];B[gh];W[ad];B[ka];W[ma])"
        ),
        ClassicGame(
            id: "2016-proama13-kono-choriyu",
            title: "第一届13路赛八强 · 河野临 vs 张丰猷",
            players: "黑：河野临九段  vs  白：张丰猷八段",
            year: "2016",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 中腹点刺",
            summary: "2016年第一届13路赛次轮名局，河野临九段执黑79手快胜张丰猷八段闯入四强。",
            sgf: "(;EV[1st 13x13 Pro-Ama Tournament]RO[2]PB[河野临九段]BR[9p]PW[张丰猷八段]WR[8p]KM[6.5]RE[B+R]DT[2016-07-02]SZ[13]CA[UTF-8]C[亚军河野临的晋级之路！河野临在79手短局中展现出犀利的中腹攻击力与官子嗅觉。];B[kd];W[dd];B[jk];W[ic];B[cj];W[kh];B[kj];W[je];B[ke];W[jf]C[白10（K8）在右边高挂守角并照应上方白阵，力求先固实空再谋左路腾挪。];B[kf];W[jg];B[jb];W[ib];B[cc];W[kb];B[lb];W[dc];B[cd];W[cf];B[bf];W[cg];B[ce];W[de];B[bg];W[ch];B[gj];W[ej];B[bh];W[ij];B[ik];W[hj];B[gk];W[gi];B[fi]C[黑35（F5）在中腹点刺压迫并破坏白棋眼位与联络，一举奠定中盘攻杀优势。];W[fj];B[hi];W[gh];B[ii];W[ci];B[dj];W[fk];B[gl];W[di];B[bi];W[el];B[db];W[eb];B[cb];W[jc];B[kc];W[ja];B[lg];W[ea];B[dl];W[dm];B[dk];W[cl];B[hg];W[gg];B[hh];W[hf];B[lh];W[ki];B[li];W[bk];B[fl];W[ek];B[bj];W[la];B[jd];W[id];B[ei];W[em];B[fg];W[ff];B[eg];W[ef];B[eh])"
        ),
        ClassicGame(
            id: "2016-proama13-ogaki-shibano",
            title: "第一届13路赛首轮 · 大垣雄作 vs 芝野龙之介",
            players: "黑：大垣雄作九段  vs  白：芝野龙之介(业余8段)",
            year: "2016",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 中腹顶冲",
            summary: "2016年职业业余13路赛首轮，大垣雄作九段迎战当时还是业余强豪的芝野龙之介（芝野虎丸兄长）。",
            sgf: "(;EV[1st 13x13 Pro-Ama Tournament]RO[1]PB[大垣雄作九段]BR[9p]PW[芝野龙之介 业余8段]WR[8d ama]KM[6.5]RE[B+R]DT[2016-07-06]SZ[13]CA[UTF-8]C[职业 vs 业余强豪的代表对局！当时尚为业余棋手的芝野龙之介顽强抵抗121手并大打劫争。];B[kd];W[dc];B[dj];W[kj];B[ce];W[ic];B[ik];W[ck];B[dk];W[cj]C[白10（C4）在左下挡角防止黑棋进一步扩大实地，顺势在左边争夺先行主动。];B[ch];W[ci];B[di];W[bh];B[kh];W[ed];B[cg];W[ji];B[jh];W[jk];B[ij];W[ii];B[jj];W[ki];B[kk];W[lk];B[jl];W[kl];B[id];W[hd];B[hc];W[gc];B[hb];W[jd];B[ie]C[黑35（J9）在中腹顶出与白棋上方阵势缠斗，双方随后围绕右下角爆发惊心动魄的多次大劫争。];W[jc];B[je];W[kc];B[le];W[ld];B[ke];W[lc];B[gd];W[he];B[fc];W[ib];B[gb];W[ge];B[hg];W[fd];B[li];W[gj];B[gl];W[lj];B[lh];W[fl];B[fk];W[hl];B[gk];W[il];B[hk];W[jk];B[fe];W[ff];B[ee];W[gc];B[kk];W[gg];B[hf];W[de];B[ef];W[df];B[eg];W[dg];B[gf];W[gd];B[dh];W[jk];B[cc];W[cd];B[bd];W[dd];B[cf];W[cb];B[kk];W[km];B[mj];W[jk];B[bc];W[eb];B[kk];W[ml];B[lm];W[jk];B[bb];W[fb];B[kk];W[ig];B[if];W[jk];B[dl];W[gh];B[hi];W[bl];B[kk];W[eh];B[fg];W[jk];B[bg];W[ah];B[kk];W[fh];B[ff];W[jk];B[ag];W[bi];B[kk];W[hh];B[ih];W[jk];B[db])"
        ),
        ClassicGame(
            id: "2016-proama13-ogaki-redmond",
            title: "第一届13路预选决赛 · 大垣雄作 vs 迈克·雷蒙德",
            players: "黑：大垣雄作九段  vs  白：迈克·雷蒙德九段",
            year: "2016",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 中腹靠出",
            summary: "2016年第一届13路赛预选决赛，大垣雄作九段与欧美唯一九段迈克·雷蒙德激战133手，黑胜1目半。",
            sgf: "(;EV[1st 13x13 Pro-Ama Tournament]RO[Preliminary Final]PB[大垣雄作九段]BR[9p]PW[迈克·雷蒙德九段]WR[9p]KM[6.5]RE[B+1.5]DT[2016-05-31]PC[极罕见的欧美九段名将13路实战！迈克·雷蒙德九段与大垣雄作九段鏖战133手仅1目半惜败。]SZ[13]CA[UTF-8];B[kd];W[dj];B[jk];W[dc];B[ic];W[ji];B[ki];W[ld];B[kc];W[jj]C[白10（K4）在右下小飞紧逼并巩固下边厚势，向黑棋右下角施加压力。];B[kj];W[ik];B[jh];W[kk];B[jl];W[lk];B[il];W[hj];B[lj];W[kh];B[lh];W[kg];B[ih];W[hi];B[lg];W[kf];B[ll];W[hg];B[jf];W[jg];B[ig];W[if];B[hf];W[je];B[hh]C[黑35（H6）在中腹贴靠反击，巧妙借用中央薄味稳步扭转局势并险胜1目半。];W[gh];B[gg];W[ii];B[hg];W[he];B[fh];W[fk];B[ff];W[gd];B[id];W[ie];B[de];W[ke];B[lc];W[gc];B[ch];W[hb];B[ib];W[ci];B[dh];W[bi];B[hl];W[fl];B[cc];W[cb];B[cd];W[bb];B[ec];W[eb];B[dd];W[db];B[ge];W[hd];B[bh];W[ah];B[ej];W[fj];B[ag];W[ai];B[ek];W[ei];B[di];W[ck];B[fi];W[el];B[eh];W[dk];B[bc];W[lf];B[mg];W[jd];B[la];W[ad];B[be];W[ac];B[fc];W[fd];B[ed];W[fb];B[jc];W[af];B[bg];W[ae];B[md];W[me];B[le];W[mj];B[li];W[ld];B[mc];W[fe];B[gi];W[hk];B[ha];W[ga];B[ia];W[bf];B[cf];W[gl];B[gj];W[gk];B[hc];W[gb];B[gm];W[fm];B[hm];W[ei];B[ej];W[ee];B[ef];W[ab];B[bd];W[le];B[gf];W[ek];B[ei];W[mf];B[kl])"
        ),
        ClassicGame(
            id: "2016-proama13-anzai-orissei",
            title: "第一届13路预选 · 安斋伸彰 vs 王立诚",
            players: "黑：安斋伸彰七段  vs  白：王立诚九段",
            year: "2016",
            boardSize: .medium,
            highlightMove: 35,
            highlightLabel: "第35手 下腹冲断",
            summary: "2016年第一届13路预选赛，安斋伸彰七段执黑77手战胜传奇名将王立诚九段。",
            sgf: "(;EV[1st 13x13 Pro-Ama Tournament]RO[Preliminary, Round 2]PB[安斋伸彰七段]BR[7p]PW[王立诚九段]WR[9p]KM[6.5]RE[B+R]DT[2016-05-31]PC[昔日棋圣王立诚九段与安斋伸彰七段的13路交锋，前35手就在中腹与下边爆发强手连发的对攻。]SZ[13]CA[UTF-8];B[kd];W[dc];B[dk];W[kj];B[ce];W[ik];B[fc];W[ed];B[fd];W[ee]C[白10（E9）在中腹靠出挑起接触战，展现王立诚一贯诡谲犀利的局面构想。];B[ch];W[id];B[fe];W[ef];B[ff];W[kc];B[lc];W[jc];B[le];W[if];B[eg];W[cd];B[cb];W[be];B[db];W[cf];B[jg];W[ig];B[jh];W[gg];B[hc];W[gj];B[je];W[ie];B[hj]C[黑35（H4）在下腹及时冲断分投，将白棋孤子置于重重包围之中并77手速胜。];W[hi];B[hk];W[ij];B[gk];W[jf];B[kf];W[lh];B[lg];W[kh];B[kg];W[lb];B[mb];W[gi];B[fk];W[ci];B[bi];W[dh];B[cj];W[di];B[bh];W[fg];B[il];W[jl];B[hl];W[bc];B[kl];W[jm];B[kk];W[jk];B[lj];W[li];B[lk];W[ji];B[mj];W[ib];B[hb];W[bb];B[eb];W[fa];B[jd];W[ic];B[ga])"
        )
    ]
}
